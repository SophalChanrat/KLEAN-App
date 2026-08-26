/**
 * One-off backfill: legacy `phone` -> `phone_num` on users/{uid}.
 *
 * Replaces the `'phone': FieldValue.delete()` that used to run on every
 * sign-in and every profile save. That destroyed the legacy field on every
 * write, whether or not anything had migrated it first, so a user who had a
 * value only in `phone` silently lost it.
 *
 * Run once, from a machine with admin credentials:
 *
 *   npm i firebase-admin
 *   GOOGLE_APPLICATION_CREDENTIALS=./service_key.json \
 *     node scripts/migrate_phone_field.js --dry-run
 *   GOOGLE_APPLICATION_CREDENTIALS=./service_key.json \
 *     node scripts/migrate_phone_field.js
 *
 * Idempotent: re-running it is a no-op once every doc is migrated.
 */
const admin = require('firebase-admin');

const DRY_RUN = process.argv.includes('--dry-run');
const BATCH_LIMIT = 400; // Firestore caps a write batch at 500.

admin.initializeApp();
const db = admin.firestore();

async function main() {
  const snapshot = await db.collection('users').get();

  let migrated = 0;
  let clearedOnly = 0;
  let batch = db.batch();
  let pending = 0;

  for (const doc of snapshot.docs) {
    const data = doc.data();
    if (!('phone' in data)) continue;

    const legacy = typeof data.phone === 'string' ? data.phone.trim() : '';

    const update = { phone: admin.firestore.FieldValue.delete() };

    // Only promote the legacy value when phone_num has nothing usable --
    // never overwrite a number the user has since entered.
    const current = typeof data.phone_num === 'string' ? data.phone_num.trim() : '';
    if (legacy && !current) {
      update.phone_num = legacy;
      migrated++;
    } else {
      clearedOnly++;
    }

    console.log(
      `${DRY_RUN ? '[dry-run] ' : ''}${doc.id}: ` +
        (update.phone_num ? `phone "${legacy}" -> phone_num` : 'drop empty/duplicate phone')
    );

    if (DRY_RUN) continue;

    batch.update(doc.ref, update);
    if (++pending >= BATCH_LIMIT) {
      await batch.commit();
      batch = db.batch();
      pending = 0;
    }
  }

  if (!DRY_RUN && pending > 0) await batch.commit();

  console.log(
    `\n${DRY_RUN ? 'Would migrate' : 'Migrated'} ${migrated} value(s); ` +
      `${clearedOnly} doc(s) had nothing to promote. ` +
      `${snapshot.size} user doc(s) scanned.`
  );
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
