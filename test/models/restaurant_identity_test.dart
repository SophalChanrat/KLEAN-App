import 'package:flutter_test/flutter_test.dart';
import 'package:klean_app/models/restaurant_model.dart';

/// H-1: `uid` meant the document ID on one path and the owner's auth UID on
/// another. These lock the split.
void main() {
  Restaurant read(Map<String, dynamic> data, {String? id, String? ownerUid}) =>
      Restaurant.fromMap(data, id: id, ownerUid: ownerUid);

  group('identity', () {
    test('an explicit id beats every legacy key', () {
      final restaurant = read({
        'name': 'Malis',
        'id': 'stale',
        'restaurant_id': 'also-stale',
      }, id: 'doc1');

      expect(restaurant.id, 'doc1');
    });

    test('ownerUid is only ever what the caller supplies', () {
      expect(read({'name': 'Malis', 'uid': 'owner1'}).ownerUid, isNull);
      expect(read({'name': 'Malis'}, ownerUid: 'owner1').ownerUid, 'owner1');
    });

    test('the stored uid is never read as a document id', () {
      final restaurant = read({'name': 'Malis', 'uid': 'owner1'});

      expect(restaurant.id, isEmpty);
      expect(Restaurant.idKeys, isNot(contains('uid')));
    });

    test('id falls back through the legacy keys in order', () {
      expect(read({'restaurantId': 'r1'}).id, 'r1');
      expect(read({'documentId': 'd1', 'restaurantId': 'r1'}).id, 'd1');
    });
  });

  group('toMap', () {
    const restaurant = Restaurant(
      id: 'doc1',
      ownerUid: 'owner1',
      name: 'Malis',
      address: 'Street 240',
      phone: '012345678',
    );

    test('writes the owner uid the rules compare against', () {
      expect(restaurant.toMap()['uid'], 'owner1');
    });

    test('does not write the document id, which is not a field', () {
      expect(restaurant.toMap().containsKey('id'), isFalse);
    });

    test('a write-read cycle cannot resurrect the id from the owner uid', () {
      final round = Restaurant.fromMap(restaurant.toMap());

      expect(
        round.id,
        isEmpty,
        reason: 'the document knows its id, data does not',
      );
      expect(round.ownerUid, isNull);
    });

    test('the stored fields survive a cycle', () {
      final round = Restaurant.fromMap(restaurant.toMap());

      expect(round.name, 'Malis');
      expect(round.address, 'Street 240');
    });
  });
}
