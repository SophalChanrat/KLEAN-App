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
 * --dry-run writes nothing and prints a census of which keys actually occur.
 * Read that first: nobody has been able to see the live schema, so it is the
 * evidence for whether the canonical choices below are the right ones.
 *
 * Idempotent: re-running it is a no-op once every doc is migrated.
 */
const admin = require('firebase-admin');

const DRY_RUN = process.argv.includes('--dry-run');
const BATCH_LIMIT = 400; // Firestore caps a write batch at 500.

// canonical <- the older keys that mean the same thing, in fromMap's order.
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

admin.initializeApp();
const db = admin.firestore();

async function main() {
  const snapshot = await db.collection('restaurants').get();

  const census = new Map();
  const note = (key) => census.set(key, (census.get(key) || 0) + 1);

  let touched = 0;
  let ownerUidLooksLikeDocId = 0;
  let ownerUidMissing = 0;
  let batch = db.batch();
  let pending = 0;

  for (const doc of snapshot.docs) {
    const data = doc.data();
    const update = {};

    for (const [canonical, aliases] of Object.entries(ALIASES)) {
      for (const alias of aliases) {
        if (!(alias in data)) continue;
        note(alias);

        // Promote only when the canonical key has nothing usable: never
        // overwrite a value someone has already set correctly.
        if (isEmpty(data[canonical]) && !isEmpty(data[alias])) {
          update[canonical] = data[alias];
        }
        update[alias] = admin.firestore.FieldValue.delete();
      }
    }

    for (const key of STRAY_ID_KEYS) {
      if (!(key in data)) continue;
      note(key);
      update[key] = admin.firestore.FieldValue.delete();
    }

    // Reported, never written. firestore.rules:13 gates writes on this field,
    // so guessing an owner would hand someone else's restaurant away.
    if (isEmpty(data.uid)) {
      ownerUidMissing++;
    } else if (data.uid === doc.id) {
      ownerUidLooksLikeDocId++;
      console.warn(`  ! ${doc.id}: uid equals the document id, not an owner`);
    }

    const keys = Object.keys(update);
    if (keys.length === 0) continue;
    touched++;

    console.log(`${DRY_RUN ? '[dry-run] ' : ''}${doc.id}: ${keys.join(', ')}`);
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

  console.log(
    `\nOwner uid: ${ownerUidMissing} doc(s) have none, ` +
      `${ownerUidLooksLikeDocId} hold their own document id. ` +
      'Neither is repaired here -- firestore.rules gates writes on that field, ' +
      'so it has to be set deliberately.'
  );
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
