/**
 * One-off normalisation of `restaurants/{id}` onto one key per field (H-1).
 *
 * `Restaurant.fromMap` reads each field through a chain of alternative keys —
 * `category ?? cuisineType`, `avgRating ?? avg_rating ?? averageRating ??
 * average_rating ?? rating`, and so on. Those chains encode a schema nobody
 * decided on, and they cannot be deleted while documents still use the older
 * keys. This moves every document onto the canonical key, after which the
 * chains in restaurant_model.dart can go (roadmap item 18's second half).
 *
 * Run once, from a machine with admin credentials:
 *
 *   npm i firebase-admin
 *   GOOGLE_APPLICATION_CREDENTIALS=./service_key.json \
 *     node scripts/migrate_restaurant_schema.js --dry-run
 *   GOOGLE_APPLICATION_CREDENTIALS=./service_key.json \
 *     node scripts/migrate_restaurant_schema.js
 *
 * --dry-run writes nothing and prints a census of which keys actually occur,
 * plus every document holding two aliases with different values. Read that
 * first: nobody has been able to see the live schema, so it is the evidence
 * for whether the canonical choices below are the right ones.
 *
 * Idempotent: re-running it is a no-op once every doc is migrated.
 *
 * Tested by migrate_restaurant_schema.test.js, which needs no credentials:
 *
 *   node --test scripts/migrate_restaurant_schema.test.js
 *
 * (not `--test scripts/` — that also loads the other scripts, which connect
 * to Firestore on require. Worth wiring into CI, roadmap item 38.)
 */

// canonical <- the older keys that mean the same thing, in fromMap's order.
// Order is load-bearing: fromMap reads through `??`, so the FIRST non-empty
// key wins, and planUpdate has to promote the same one.
const ALIASES = {
  restaurantName: ['restaurant_name', 'name'],
  address: ['location'],
  coverImageUrl: ['imageUrl', 'image_url'],
  contactInfo: ['email'],
  category: ['cuisineType'],
  ambience: ['ambitence'],
  features: ['amenities'],
  targetCustomers: ['dinerTypes'],
  avgRating: ['avg_rating', 'averageRating', 'average_rating', 'rating'],
  restaurant_id: ['restaurantId'],
  owner_id: ['ownerId'],
  price_tier_id: ['priceTierId'],
  open_hour_id: ['openHourId'],
  openingHours: ['opening_hours'],
};

// The document ID is not a field. Any of these stored on the document is a
// copy of something the snapshot already knows, and the app no longer reads
// them -- Restaurant.fromFirestore takes doc.id.
const STRAY_ID_KEYS = [
  'id',
  '_id',
  'doc_id',
  'docId',
  'document_id',
  'documentId',
  'restaurant_uid',
  'restaurantUid',
];

const isEmpty = (value) =>
  value === undefined ||
  value === null ||
  (typeof value === 'string' && value.trim() === '');

/**
 * What this document needs, as plain data: `set` are values to write, `remove`
 * are keys to drop. Pure, so the ordering rule above is testable without
 * Firestore.
 */
function planUpdate(data) {
  const set = {};
  const remove = [];

  for (const [canonical, aliases] of Object.entries(ALIASES)) {
    for (const alias of aliases) {
      if (!(alias in data)) continue;

      // Promote only when nothing usable is there yet -- neither on the
      // document nor already promoted this pass. Checking `data` alone would
      // let each later alias overwrite the earlier one, so the LAST alias
      // would win while fromMap's `??` chain takes the FIRST.
      if (
        isEmpty(data[canonical]) &&
        isEmpty(set[canonical]) &&
        !isEmpty(data[alias])
      ) {
        set[canonical] = data[alias];
      }
      remove.push(alias);
    }
  }

  for (const key of STRAY_ID_KEYS) {
    if (key in data) remove.push(key);
  }

  return { set, remove };
}

/**
 * Documents where two keys for one field disagree. Whichever loses is deleted
 * and unrecoverable, so the operator sees these before anything is written.
 */
function findConflicts(data) {
  const conflicts = [];

  for (const [canonical, aliases] of Object.entries(ALIASES)) {
    const present = [canonical, ...aliases]
      .filter((key) => key in data && !isEmpty(data[key]))
      .map((key) => [key, data[key]]);

    const distinct = new Set(present.map(([, value]) => JSON.stringify(value)));
    if (present.length > 1 && distinct.size > 1) {
      conflicts.push({ canonical, present });
    }
  }

  return conflicts;
}

async function run() {
  const admin = require('firebase-admin');

  const DRY_RUN = process.argv.includes('--dry-run');
  const BATCH_LIMIT = 400; // Firestore caps a write batch at 500.

  admin.initializeApp();
  const db = admin.firestore();

  const snapshot = await db.collection('restaurants').get();

  const census = new Map();
  const conflicted = [];

  let touched = 0;
  let ownerUidLooksLikeDocId = 0;
  let ownerUidMissing = 0;
  let batch = db.batch();
  let pending = 0;

  for (const doc of snapshot.docs) {
    const data = doc.data();
    const { set, remove } = planUpdate(data);

    for (const key of remove) census.set(key, (census.get(key) || 0) + 1);

    for (const conflict of findConflicts(data)) {
      conflicted.push({ id: doc.id, ...conflict });
    }

    // Reported, never written. firestore.rules:13 gates writes on this field,
    // so guessing an owner would hand someone else's restaurant away.
    if (isEmpty(data.uid)) {
      ownerUidMissing++;
    } else if (data.uid === doc.id) {
      ownerUidLooksLikeDocId++;
    }

    if (remove.length === 0 && Object.keys(set).length === 0) continue;
    touched++;

    const update = { ...set };
    for (const key of remove) update[key] = admin.firestore.FieldValue.delete();

    console.log(
      `${DRY_RUN ? '[dry-run] ' : ''}${doc.id}: ` +
        `${Object.keys(update).join(', ')}`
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

  console.log(`\n${snapshot.size} restaurant doc(s) scanned.`);
  console.log(`${DRY_RUN ? 'Would touch' : 'Touched'} ${touched}.`);

  if (census.size > 0) {
    console.log('\nLegacy keys found:');
    for (const [key, count] of [...census].sort((a, b) => b[1] - a[1])) {
      console.log(`  ${String(count).padStart(5)}  ${key}`);
    }
  } else {
    console.log('\nNo legacy keys. The fallback chains can be deleted.');
  }

  if (conflicted.length > 0) {
    console.warn(
      `\n! ${conflicted.length} field(s) across the collection hold two keys ` +
        'with different values. The one this script keeps is the first listed; ' +
        'the rest are deleted and cannot be recovered. Check these before ' +
        'running without --dry-run:'
    );
    for (const { id, canonical, present } of conflicted) {
      const shown = present
        .map(([key, value]) => `${key}=${JSON.stringify(value)}`)
        .join('  ');
      console.warn(`  ${id}  ${canonical}:  ${shown}`);
    }
  }

  console.log(
    `\nOwner uid: ${ownerUidMissing} doc(s) have none, ` +
      `${ownerUidLooksLikeDocId} hold their own document id. ` +
      'Neither is repaired here -- firestore.rules gates writes on that field, ' +
      'so it has to be set deliberately.'
  );
}

module.exports = { ALIASES, STRAY_ID_KEYS, isEmpty, planUpdate, findConflicts };

if (require.main === module) {
  run().catch((err) => {
    console.error(err);
    process.exit(1);
  });
}
