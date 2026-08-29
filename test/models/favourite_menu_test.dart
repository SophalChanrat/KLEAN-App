import 'package:flutter_test/flutter_test.dart';
import 'package:klean_app/models/favourite_menu_model.dart';

void main() {
  Map<String, dynamic> stored() => {
    'restaurant_id': 'r1',
    'menu_id': 'm1',
    'name': 'Amok',
    'short_description': 'Steamed fish curry',
    'rating': 4.5,
    'price': 7.5,
    'discounted_price': '6',
    'original_price': '7.50',
    'image_url': 'https://example.test/amok.png',
    'color': 0xFFFFC107,
  };

  group('fromMap', () {
    test('round-trips every stored field', () {
      final menu = FavouriteMenu.fromMap(stored(), favoriteId: 'fav1');

      expect(menu.toMap(), stored());
      expect(menu.favoriteId, 'fav1');
    });

    test('falls back to discounted_price when price is absent', () {
      final data = stored()..remove('price');

      expect(FavouriteMenu.fromMap(data).price, 6);
    });

    test('is zero when neither price is readable', () {
      final data = stored()
        ..remove('price')
        ..['discounted_price'] = 'free';

      expect(FavouriteMenu.fromMap(data).price, 0);
    });

    test('supplies defaults for a sparse document', () {
      final menu = FavouriteMenu.fromMap({'menu_id': 'm1'});

      expect(menu.name, 'Menu');
      expect(menu.shortDescription, '');
      expect(menu.rating, 0);
      expect(menu.discountedPrice, '0');
      expect(menu.originalPrice, isNull);
      expect(menu.imageUrl, 'assets/images/restaurant_test.png');
      expect(menu.colorValue, isNull);
    });

    test('is stable across a second write-read cycle', () {
      for (final data in [
        stored(),
        {'menu_id': 'm1'},
        {'name': 'Amok', 'discounted_price': '', 'original_price': '  '},
      ]) {
        final once = FavouriteMenu.fromMap(data).toMap();
        final twice = FavouriteMenu.fromMap(once).toMap();

        expect(twice, once, reason: 'drifted on $data');
      }
    });

    test('reads a colour stored as a numeric string', () {
      final data = stored()..['color'] = '4294951175';

      expect(FavouriteMenu.fromMap(data).colorValue, 4294951175);
    });

    test('treats a blank original_price as absent', () {
      final data = stored()..['original_price'] = '  ';

      expect(FavouriteMenu.fromMap(data).originalPrice, isNull);
      expect(FavouriteMenu.fromMap(data).toMap()['original_price'], '');
    });
  });

  group('fromScreen', () {
    test('coalesces a missing price out of discountedPrice', () {
      final menu = FavouriteMenu.fromScreen(
        name: 'Amok',
        shortDescription: '',
        rating: 4.5,
        discountedPrice: '6',
        imageUrl: 'x.png',
      );

      expect(menu.price, 6);
    });

    test('keeps an explicit price', () {
      final menu = FavouriteMenu.fromScreen(
        name: 'Amok',
        shortDescription: '',
        rating: 4.5,
        discountedPrice: '6',
        imageUrl: 'x.png',
        price: 7.5,
      );

      expect(menu.price, 7.5);
    });
  });

  group('key', () {
    FavouriteMenu menu({
      String? restaurantId,
      String? menuId,
      String name = 'Amok',
    }) => FavouriteMenu(
      name: name,
      imageUrl: 'x.png',
      price: 0,
      restaurantId: restaurantId,
      menuId: menuId,
    );

    test('uses both ids when both are present', () {
      expect(menu(restaurantId: 'r1', menuId: 'm1').key, 'menu:r1:m1');
    });

    test('falls back to the name when menuId is missing', () {
      expect(menu(restaurantId: 'r1').key, 'name:r1:amok');
    });

    test('falls back to the name when restaurantId is missing', () {
      expect(menu(menuId: 'm1').key, 'name::amok');
    });

    test('lower-cases and trims the name branch', () {
      expect(menu(restaurantId: 'r1', name: '  AMOK ').key, 'name:r1:amok');
    });

    test('is empty when there is nothing to key on', () {
      expect(menu(name: '   ').key, isEmpty);
    });

    test('survives copyWith', () {
      final original = menu(restaurantId: 'r1', menuId: 'm1');

      expect(original.copyWith(favoriteId: 'fav1').key, original.key);
    });
  });
}
