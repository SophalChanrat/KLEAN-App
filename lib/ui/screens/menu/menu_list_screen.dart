import 'package:flutter/material.dart';
import 'package:klean_app/core/logging/app_log.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/data/repository/restuarant_repository.dart';
import 'package:klean_app/models/menu.dart';
import 'package:klean_app/models/promotion.dart';
import 'package:klean_app/router/app_router.dart';
import 'package:klean_app/ui/screens/menu/widgets/menu_card.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:provider/provider.dart';
import 'package:klean_app/ui/screens/favourite/viewmodel/favourite_viewmodel.dart';

class MenuListScreen extends StatefulWidget {
  final String? restaurantId;
  final String? restaurantName;
  final String? promotedMenuItemId;

  const MenuListScreen({
    super.key,
    this.restaurantId,
    this.restaurantName,
    this.promotedMenuItemId,
  });

  @override
  State<MenuListScreen> createState() => _MenuListScreenState();
}

class _MenuListScreenState extends State<MenuListScreen> {
  final RestaurantRepository _repository = RestaurantRepository();
  List<Menu> _menus = const [];
  List<Promotion> _promotions = const [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchMenus();
  }

  Future<void> _fetchMenus() async {
    final restaurantId = widget.restaurantId;
    if (restaurantId == null || restaurantId.isEmpty) {
      setState(() {
        _menus = const [];
        _errorMessage = 'Restaurant is missing.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final items = await _repository.getMenuByRestaurant(restaurantId);
      final promotions = await _repository.getPromotionsByRestaurant(
        restaurantId,
      );
      setState(() {
        _menus = items;
        _promotions = promotions;
      });
    } catch (e) {
      AppLog.w('_fetchMenus failed', e);
      setState(() {
        _errorMessage = 'Failed to load menu.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  double? _discountedPriceFor(Menu menu) {
    final activeDiscountPromotions = _promotions.where((promotion) {
      final normalizedType = (promotion.scope ?? '')
          .trim()
          .toLowerCase()
          .replaceAll('-', '_')
          .replaceAll(' ', '_');
      final normalizedOfferType = (promotion.benefitType ?? '')
          .trim()
          .toLowerCase()
          .replaceAll('-', '_')
          .replaceAll(' ', '_');
      final isDiscountOffer = normalizedOfferType != 'non_discount';

      final isRestaurantPromotion =
          normalizedType == 'overall' ||
          normalizedType == 'restaurant' ||
          normalizedType == 'restaurant_discount' ||
          normalizedType == 'restaurantdiscount';
      final isMenuPromotion =
          normalizedType == 'menu_item' ||
          normalizedType == 'menuitem' ||
          normalizedType == 'menu_discount' ||
          normalizedType == 'menudiscount';

      if (!isRestaurantPromotion && !isMenuPromotion) {
        return false;
      }

      if (!isDiscountOffer) {
        return false;
      }

      if (promotion.status != PromotionStatus.active) {
        return false;
      }

      final now = DateTime.now();
      if (promotion.startDate != null && now.isBefore(promotion.startDate!)) {
        return false;
      }
      if (promotion.endDate != null && now.isAfter(promotion.endDate!)) {
        return false;
      }

      if (isRestaurantPromotion) {
        return true;
      }

      final targetMenuId = (promotion.menuItemId ?? '').trim();
      if (targetMenuId.isEmpty) return false;

      final currentMenuId = (menu.menuId ?? '').trim();
      return currentMenuId.isNotEmpty && currentMenuId == targetMenuId;
    }).toList();

    if (activeDiscountPromotions.isEmpty) return null;

    double? bestPrice;
    for (final promotion in activeDiscountPromotions) {
      final normalizedBenefitType = (promotion.benefitType ?? '')
          .trim()
          .toLowerCase()
          .replaceAll('-', '_')
          .replaceAll(' ', '_');
      final value = promotion.benefitValue ?? promotion.discountValue;

      final candidates = <double>[];
      if (value != null && value > 0) {
        final isFixedAmountType =
            normalizedBenefitType == 'amount' ||
            normalizedBenefitType == 'fixed' ||
            normalizedBenefitType == 'flat';

        if (isFixedAmountType) {
          candidates.add(menu.price - value);
        } else {
          candidates.add(menu.price * (1 - (value / 100)));
        }
      }

      if (candidates.isEmpty) {
        continue;
      }

      final candidatePrice = candidates.reduce((a, b) => a < b ? a : b);
      final clamped = candidatePrice < 0 ? 0.0 : candidatePrice;

      if (bestPrice == null || clamped < bestPrice) {
        bestPrice = clamped;
      }
    }

    if (bestPrice == null || bestPrice >= menu.price) {
      return null;
    }

    return double.parse(bestPrice.toStringAsFixed(2));
  }

  Color _colorForMenu(String? category) {
    switch ((category ?? '').toLowerCase()) {
      case 'drink':
      case 'beverage':
        return KleanCategoryColors.lightBlue;
      case 'dessert':
        return KleanCategoryColors.pinkAccent;
      case 'main':
      case 'main_course':
        return KleanCategoryColors.orange;
      default:
        return KleanCategoryColors.fallback;
    }
  }

  @override
  Widget build(BuildContext context) {
    final favouriteVm = context.watch<FavouriteViewModel>();

    return Scaffold(
      backgroundColor: KleanColors.primary,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Scrollable yellow header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: KleanSpacings.m,
                  vertical: KleanSpacings.l,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                      color: KleanColors.textPrimary,
                    ),
                    const SizedBox(width: KleanSpacings.s),
                    Text(
                      widget.restaurantName?.trim().isNotEmpty == true
                          ? '${widget.restaurantName} Menu'
                          : 'Menu',
                      style: KleanTextStyles.heading.copyWith(
                        fontWeight: FontWeight.bold,
                        color: KleanColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // White list area
            SliverFillRemaining(
              hasScrollBody: false,
              child: Container(
                decoration: const BoxDecoration(
                  color: KleanColors.surface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(KleanSpacings.l),
                  child: _buildBody(favouriteVm),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(FavouriteViewModel favouriteVm) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _errorMessage!,
              style: KleanTextStyles.label.copyWith(
                color: KleanColors.textSecondary,
              ),
            ),
            const SizedBox(height: KleanSpacings.s),
            TextButton(onPressed: _fetchMenus, child: const Text('Retry')),
          ],
        ),
      );
    }

    if (_menus.isEmpty) {
      return Center(
        child: Text(
          'No menu items found.',
          style: KleanTextStyles.label.copyWith(
            color: KleanColors.textSecondary,
          ),
        ),
      );
    }

    return Column(
      children: List.generate(_menus.length, (index) {
        final menu = _menus[index];
        final discounted = _discountedPriceFor(menu);
        final originalPrice = menu.price.toStringAsFixed(
          menu.price % 1 == 0 ? 0 : 2,
        );
        final discountedPrice = (discounted ?? menu.price).toStringAsFixed(
          ((discounted ?? menu.price) % 1 == 0) ? 0 : 2,
        );
        final favouriteMenu = <String, dynamic>{
          'name': menu.itemName,
          'shortDescription': menu.description.isNotEmpty
              ? menu.description
              : (menu.category ?? 'Menu item'),
          'rating': 4.5,
          'discountedPrice': discountedPrice,
          'originalPrice': discounted == null ? null : originalPrice,
          'imageUrl': (menu.imageUrl?.trim().isNotEmpty ?? false)
              ? menu.imageUrl!
              : 'assets/images/restaurant_test.png',
          'color': _colorForMenu(menu.category),
          'restaurantId': widget.restaurantId,
          'menuId': menu.menuId,
        };

        return Padding(
          padding: const EdgeInsets.only(bottom: KleanSpacings.l),
          child: MenuCard(
            name: menu.itemName,
            shortDescription: menu.description.isNotEmpty
                ? menu.description
                : (menu.category ?? 'Menu item'),
            rating: 4.5,
            discountedPrice: discountedPrice,
            originalPrice: discounted == null ? null : originalPrice,
            imageUrl: (menu.imageUrl?.trim().isNotEmpty ?? false)
                ? menu.imageUrl!
                : 'assets/images/restaurant_test.png',
            color: _colorForMenu(menu.category),
            isFavourite: favouriteVm.isMenuFavourite(favouriteMenu),
            onTap: () {
              context.push(
                AppRouter.food,
                extra: {
                  'title': menu.itemName,
                  'description': menu.description.isNotEmpty
                      ? menu.description
                      : (menu.category ?? 'Menu item'),
                  'imageUrl': (menu.imageUrl?.trim().isNotEmpty ?? false)
                      ? menu.imageUrl!
                      : 'assets/images/restaurant_test.png',
                  'price': discounted ?? menu.price,
                  'foodRating': 0.0,
                  'cookTime': '10 - 20 mins',
                  'restaurantId': widget.restaurantId,
                  'menuId': menu.menuId,
                },
              );
            },
            onFavouritePressed: () =>
                favouriteVm.toggleMenuFavourite(favouriteMenu),
          ),
        );
      }),
    );
  }
}
