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

      expect(restaurant.uid, 'highest');
    });

    test('unwraps a nested restaurant, with the outer row winning', () {
      final restaurant = Restaurant.fromRow({
        'restaurant': {'name': 'Nested', 'address': 'Street 240'},
        'name': 'Outer',
        'id': 'r1',
      });

      expect(restaurant.name, 'Outer');
      expect(restaurant.address, 'Street 240');
      expect(restaurant.uid, 'r1');
    });

    test('finds an id that only the nested map carries', () {
      final restaurant = Restaurant.fromRow({
        'restaurant': {'name': 'Nested', 'id': 'r1'},
      });

      expect(restaurant.uid, 'r1');
    });

    // fromMap resolves the id with `??`, which only skips null -- a present
    // but blank id wins over a real one further down the chain. Locked as it
    // is rather than fixed: H-1 / item 18 owns that chain.
    test('a blank id still shadows a real one (H-1, item 18)', () {
      final restaurant = Restaurant.fromRow({
        'name': 'Malis',
        'id': '   ',
        'restaurant_id': 'r1',
      });

      expect(restaurant.uid, '   ');
    });

    test('leaves uid unset when no key carries one', () {
      expect(Restaurant.fromRow({'name': 'Malis'}).uid, isNull);
    });
  });
}
