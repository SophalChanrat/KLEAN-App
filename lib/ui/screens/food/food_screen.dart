import 'dart:async';
import 'package:flutter/material.dart';
import 'package:klean_app/core/logging/app_log.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/data/repository/restuarant_repository.dart';
import 'package:klean_app/models/review.dart' as model;
import 'package:klean_app/router/app_router.dart';
import 'package:klean_app/ui/screens/favourite/viewmodel/favourite_viewmodel.dart';
import 'package:klean_app/ui/screens/food/widgets/about.dart';
import 'package:klean_app/ui/screens/food/widgets/cook_time.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/review.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:provider/provider.dart';

class FoodScreen extends StatefulWidget {
  final String title;
  final String description;
  final String imageUrl;
  final double price;
  final double initialFoodRating;
  final String cookTime;
  final String? restaurantId;
  final String? menuId;

  const FoodScreen({
    super.key,
    this.title = 'Food Item',
    this.description = 'No description available.',
    this.imageUrl = 'assets/images/restaurant_test.png',
    this.price = 0,
    this.initialFoodRating = 0,
    this.cookTime = '10 - 20 mins',
    this.restaurantId,
    this.menuId,
  });

  @override
  State<FoodScreen> createState() => _FoodScreenState();
}

class _FoodScreenState extends State<FoodScreen> {
  final RestaurantRepository _repository = RestaurantRepository();

  bool _isLoadingReviews = false;
  List<model.Review> _reviews = [];
  String? _reviewError;
  double _foodRating = 0;

  bool get _isNetworkImage => widget.imageUrl.startsWith('http');

  @override
  void initState() {
    super.initState();
    _foodRating = widget.initialFoodRating;
    _fetchFoodReviews();
  }

  Future<void> _fetchFoodReviews() async {
    final restaurantId = widget.restaurantId?.trim();
    final menuId = widget.menuId?.trim();

    if (restaurantId == null ||
        restaurantId.isEmpty ||
        menuId == null ||
        menuId.isEmpty) {
      return;
    }

    setState(() {
      _isLoadingReviews = true;
      _reviewError = null;
    });

    try {
      final items = await _repository.getReviewsByMenu(
        restaurantId: restaurantId,
        menuId: menuId,
      );

      final rating = items.isEmpty
          ? widget.initialFoodRating
          : items.fold<int>(0, (sum, r) => sum + r.rating) / items.length;

      if (!mounted) return;
      setState(() {
        _reviews = items;
        _foodRating = rating;
      });
    } catch (e) {
      AppLog.w('_fetchFoodReviews failed', e);
      if (!mounted) return;
      setState(() {
        _reviewError = 'Unable to load food reviews.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingReviews = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final favouriteVm = context.watch<FavouriteViewModel>();
    final favouriteMenu = <String, dynamic>{
      'name': widget.title,
      'shortDescription': widget.description,
      'rating': _foodRating,
      'discountedPrice': widget.price.toStringAsFixed(
        widget.price % 1 == 0 ? 0 : 2,
      ),
      'originalPrice': null,
      'imageUrl': widget.imageUrl,
      'color': KleanCategoryColors.fallback,
      'restaurantId': widget.restaurantId,
      'menuId': widget.menuId,
      'price': widget.price,
    };
    final isFavourite = favouriteVm.isMenuFavourite(favouriteMenu);

    final screenHeight = MediaQuery.of(context).size.height;
    const bottomPanelHeightFactor = 0.62;
    final bottomPanelTop = screenHeight * (1 - bottomPanelHeightFactor);

    return Scaffold(
      backgroundColor: KleanColors.surfaceMuted,
      body: Stack(
        children: [
          SizedBox(
            height: 360,
            width: double.infinity,
            child: _isNetworkImage
                ? Image.network(
                    widget.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Image.asset(
                      'assets/images/restaurant_test.png',
                      fit: BoxFit.cover,
                    ),
                  )
                : Image.asset(
                    widget.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Image.asset(
                      'assets/images/restaurant_test.png',
                      fit: BoxFit.cover,
                    ),
                  ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _iconCircle(
                    Icons.arrow_back_ios_new,
                    onTap: () {
                      context.pop();
                    },
                    color: KleanColors.textPrimary,
                  ),
                  _iconCircle(
                    isFavourite ? Icons.favorite : Icons.favorite_border,
                    onTap: () => favouriteVm.toggleMenuFavourite(favouriteMenu),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: screenHeight * bottomPanelHeightFactor,
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              decoration: const BoxDecoration(
                color: KleanColors.surfaceMuted,
                borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  About(
                    title: widget.title,
                    description: widget.description,
                    rating: _foodRating,
                  ),
                  CookTime(label: widget.cookTime),
                  if (_isLoadingReviews)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else if (_reviewError != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        _reviewError!,
                        style: const TextStyle(color: KleanColors.danger),
                      ),
                    )
                  else
                    Review(
                      reviews: _reviews,
                      onAddReview: () async {
                        final restaurantId = widget.restaurantId;
                        final menuId = widget.menuId;
                        if (restaurantId == null || restaurantId.isEmpty) {
                          return;
                        }
                        if (menuId == null || menuId.isEmpty) return;

                        final posted = await context.push<bool>(
                          AppRouter.addReview,
                          extra: {
                            'restaurantName': widget.title,
                            'restaurantId': restaurantId,
                            'menuId': menuId,
                          },
                        );

                        if (posted == true && mounted) {
                          unawaited(_fetchFoodReviews());
                        }
                      },
                    ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 18,
            top: bottomPanelTop - 25,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              decoration: BoxDecoration(
                color: KleanColors.surfaceMuted,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: KleanColors.shadow.withValues(alpha: 0.12),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                '\$${widget.price.toStringAsFixed(widget.price % 1 == 0 ? 0 : 2)}',
                style: const TextStyle(
                  color: KleanColors.primaryStrong,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _iconCircle(
    IconData icon, {
    Color color = KleanColors.primary,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 36,
        width: 36,
        decoration: BoxDecoration(
          color: KleanColors.surface.withValues(alpha: 0.9),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}
