/**
 * Rating aggregate triggers -- apply this in the backend repo that owns the
 * `functions` codebase declared in firebase.json.
 *
 * WHY THIS EXISTS
 * ---------------
 * The Flutter client used to recompute avgRating/reviewCount itself and write
 * the result back to restaurants/{rid} right after posting a review. That write
 * is denied by firestore.rules:13:
 *
 *     allow write: if request.auth != null && request.auth.uid == resource.data.uid;
 *
 * A reviewer is not the restaurant owner, so the write always failed -- under
 * every reading of the `uid` field:
 *
 *     uid = owner auth UID -> reviewer uid != owner uid  -> denied
 *     uid = document ID    -> reviewer uid != doc ID     -> denied
 *     uid absent           -> rule errors on the field   -> denied
 *
 * and the client swallowed the permission-denied in an empty catch, so
 * displayed ratings silently never updated and nothing was ever logged.
 *
 * Aggregates are server state. Firestore triggers run with admin privileges,
 * so they are not subject to the rules above.
 *
 * DEPLOY
 *     firebase deploy --only functions:onReviewWrite,functions:onMenuReviewWrite
 *
 * Deploy this BEFORE removing the client recompute in
 * FavouriteViewModel._refreshRestaurantStats -- see the TODO(C-1) there.
 * Until it is live, that method is the only thing producing correct ratings.
 *
 * BACKFILL
 * Existing restaurants carry whatever stale avgRating they were last written
 * with. Run backfillAggregates() once after deploying.
 */
const { onDocumentWritten } = require('firebase-functions/v2/firestore');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');

const db = getFirestore();

/** Averages `rating` across a reviews subcollection. Null when there are none. */
async function computeAggregate(reviewsRef) {
  const snap = await reviewsRef.get();

  const ratings = snap.docs
    .map((doc) => doc.get('rating'))
    .filter((value) => typeof value === 'number' && Number.isFinite(value));

  if (ratings.length === 0) return null;

  const total = ratings.reduce((sum, value) => sum + value, 0);
  return {
    average: Number((total / ratings.length).toFixed(2)),
    count: ratings.length,
  };
}

/** restaurants/{rid}/reviews/{reviewId} -> restaurants/{rid}.avgRating */
exports.onReviewWrite = onDocumentWritten(
  'restaurants/{restaurantId}/reviews/{reviewId}',
  async (event) => {
    const { restaurantId } = event.params;
    const restaurantRef = db.collection('restaurants').doc(restaurantId);

    const aggregate = await computeAggregate(restaurantRef.collection('reviews'));

    // Last review deleted: clear the aggregate rather than leaving the final
    // average frozen in place.
    await restaurantRef.set(
      aggregate
        ? {
            avgRating: aggregate.average,
            reviewCount: aggregate.count,
            updated_at: FieldValue.serverTimestamp(),
          }
        : {
            avgRating: FieldValue.delete(),
            reviewCount: 0,
            updated_at: FieldValue.serverTimestamp(),
          },
      { merge: true }
    );
  }
);

/**
 * Menu-item reviews -> menu item `food_rating`.
 *
 * Registered for both subcollection names because the client reads menu_items
 * first and falls back to the legacy menus path
 * (restuarant_repository.dart:114-137). Drop the `menus` handler once that
 * legacy data is migrated.
 */
function menuReviewHandler(menuCollection) {
  return onDocumentWritten(
    `restaurants/{restaurantId}/${menuCollection}/{menuId}/reviews/{reviewId}`,
    async (event) => {
      const { restaurantId, menuId } = event.params;
      const menuRef = db
        .collection('restaurants')
        .doc(restaurantId)
        .collection(menuCollection)
        .doc(menuId);

      const aggregate = await computeAggregate(menuRef.collection('reviews'));

      await menuRef.set(
        aggregate
          ? {
              food_rating: aggregate.average,
              foodReviewCount: aggregate.count,
              updated_at: FieldValue.serverTimestamp(),
            }
          : {
              food_rating: FieldValue.delete(),
              foodReviewCount: 0,
              updated_at: FieldValue.serverTimestamp(),
            },
        { merge: true }
      );
    }
  );
}

exports.onMenuReviewWrite = menuReviewHandler('menu_items');
exports.onLegacyMenuReviewWrite = menuReviewHandler('menus');

/**
 * One-off: recompute every restaurant aggregate from its existing reviews.
 * Existing avgRating values are stale by an unknown amount, since the client
 * write that was supposed to maintain them never succeeded.
 *
 * Invoke from the functions shell, or paste into a standalone admin script:
 *     firebase functions:shell
 *     > backfillAggregates()
 */
exports.backfillAggregates = async function backfillAggregates() {
  const restaurants = await db.collection('restaurants').get();
  let updated = 0;

  for (const restaurant of restaurants.docs) {
    const aggregate = await computeAggregate(restaurant.ref.collection('reviews'));
    if (!aggregate) continue;

    await restaurant.ref.set(
      { avgRating: aggregate.average, reviewCount: aggregate.count },
      { merge: true }
    );
    updated++;
  }

  console.log(`Backfilled ${updated} of ${restaurants.size} restaurant(s).`);
};
