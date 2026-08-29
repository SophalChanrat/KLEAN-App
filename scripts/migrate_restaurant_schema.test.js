const test = require('node:test');
const assert = require('node:assert/strict');

const {
  ALIASES,
  STRAY_ID_KEYS,
  planUpdate,
  findConflicts,
} = require('./migrate_restaurant_schema');

test('promotes the first alias, matching fromMap\'s ?? chain', () => {
  // fromMap reads avgRating ?? avg_rating ?? ... ?? rating, so 4.5 is what
  // the app shows today and 4.5 is what has to survive.
  const { set, remove } = planUpdate({ avg_rating: 4.5, rating: 3.0 });

  assert.equal(set.avgRating, 4.5);
  assert.deepEqual(remove.sort(), ['avg_rating', 'rating']);
});

test('the same rule holds for name and cover image', () => {
  const name = planUpdate({ restaurant_name: 'Malis', name: 'Stale' });
  assert.equal(name.set.restaurantName, 'Malis');

  const image = planUpdate({ imageUrl: 'new.png', image_url: 'old.png' });
  assert.equal(image.set.coverImageUrl, 'new.png');
});

test('never overwrites a canonical value that is already set', () => {
  const { set, remove } = planUpdate({
    avgRating: 5.0,
    avg_rating: 4.5,
    rating: 3.0,
  });

  assert.deepEqual(set, {});
  assert.deepEqual(remove.sort(), ['avg_rating', 'rating']);
});

test('skips empty aliases and keeps looking', () => {
  assert.equal(planUpdate({ avg_rating: '   ', rating: 3.0 }).set.avgRating, 3.0);
  assert.equal(planUpdate({ restaurant_name: null, name: 'Malis' }).set.restaurantName, 'Malis');
});

test('drops stray copies of the document id', () => {
  const { set, remove } = planUpdate({ id: 'r1', documentId: 'r1' });

  assert.deepEqual(set, {});
  assert.deepEqual(remove.sort(), ['documentId', 'id']);
});

test('leaves the owner uid alone', () => {
  const { set, remove } = planUpdate({ uid: 'owner1' });

  assert.deepEqual(set, {});
  assert.deepEqual(remove, []);
  assert.ok(!STRAY_ID_KEYS.includes('uid'));
});

test('is a no-op on an already-canonical document', () => {
  const canonical = { restaurantName: 'Malis', category: 'khmer', avgRating: 4.5 };
  const { set, remove } = planUpdate(canonical);

  assert.deepEqual(set, {});
  assert.deepEqual(remove, []);
});

test('is idempotent: applying the plan twice changes nothing', () => {
  const before = { avg_rating: 4.5, rating: 3.0, name: 'Malis', id: 'r1' };

  const first = planUpdate(before);
  const after = { ...before, ...first.set };
  for (const key of first.remove) delete after[key];

  assert.deepEqual(planUpdate(after), { set: {}, remove: [] });
  assert.equal(after.avgRating, 4.5);
  assert.equal(after.restaurantName, 'Malis');
});

test('reports two keys that disagree, and stays quiet when they agree', () => {
  const conflicts = findConflicts({ avg_rating: 4.5, rating: 3.0 });
  assert.equal(conflicts.length, 1);
  assert.equal(conflicts[0].canonical, 'avgRating');

  assert.deepEqual(findConflicts({ avg_rating: 4.5, rating: 4.5 }), []);
  assert.deepEqual(findConflicts({ avg_rating: 4.5 }), []);
  assert.deepEqual(findConflicts({ avgRating: 4.5, rating: '  ' }), []);
});

test('every alias list is ordered as one field, canonical excluded', () => {
  for (const [canonical, aliases] of Object.entries(ALIASES)) {
    assert.ok(!aliases.includes(canonical), `${canonical} lists itself`);
    assert.equal(new Set(aliases).size, aliases.length, `${canonical} repeats`);
  }
});
