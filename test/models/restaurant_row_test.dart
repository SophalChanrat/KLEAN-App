import 'package:flutter_test/flutter_test.dart';
import 'package:klean_app/models/restaurant_model.dart';

/// Restaurant.fromRow replaces two normalisers that lived in two ViewModels.
/// Both re-implemented the id chain fromMap already has; only one also
/// unwrapped a nested `restaurant`. These lock that behaviour.
void main() {
  group('Restaurant.fromRow', () {
    test('takes the id from the highest-priority key present', () {
      final restaurant = Restaurant.fromRow({
        'name': 'Malis',
        'uid': 'lowest',
        'restaurant_id': 'middle',
        'doc_id': 'highest',
      });

      expect(restaurant.id, 'highest');
    });

    test('unwraps a nested restaurant, with the outer row winning', () {
      final restaurant = Restaurant.fromRow({
        'restaurant': {'name': 'Nested', 'address': 'Street 240'},
        'name': 'Outer',
        'id': 'r1',
      });

      expect(restaurant.name, 'Outer');
      expect(restaurant.address, 'Street 240');
      expect(restaurant.id, 'r1');
    });

    test('finds an id that only the nested map carries', () {
      final restaurant = Restaurant.fromRow({
        'restaurant': {'name': 'Nested', 'id': 'r1'},
      });

      expect(restaurant.id, 'r1');
    });

    // Was a bug until item 18: the chain was `??`, which only skips null, so
    // a present-but-blank id shadowed a real one further down.
    test('skips a blank id and keeps looking', () {
      final restaurant = Restaurant.fromRow({
        'name': 'Malis',
        'id': '   ',
        'restaurant_id': 'r1',
      });

      expect(restaurant.id, 'r1');
    });

    // The nearby endpoint's contract is unverified. If it returns the document
    // identifier under a bare `uid`, these rows now get no id -- the symptom
    // would be nearby cards that are not tappable, with nothing in the logs.
    // Recorded rather than accommodated: `uid` means owner (H-1), and the
    // backend spellings restaurant_uid/restaurantUid are still honoured.
    test('a bare uid is not an id, even from the backend', () {
      expect(Restaurant.fromRow({'name': 'Malis', 'uid': 'x'}).id, isEmpty);
      expect(
        Restaurant.fromRow({'name': 'Malis', 'restaurant_uid': 'x'}).id,
        'x',
      );
    });

    test('trims the id it resolves', () {
      expect(Restaurant.fromRow({'id': ' r1 '}).id, 'r1');
    });

    test('leaves uid unset when no key carries one', () {
      expect(Restaurant.fromRow({'name': 'Malis'}).id, isEmpty);
    });
  });
}
