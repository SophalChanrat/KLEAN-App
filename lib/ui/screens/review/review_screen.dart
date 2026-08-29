import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/router/app_router.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/review_tile.dart';
import 'package:klean_app/ui/screens/review/viewmodels/review_viewmodel.dart';
import 'package:klean_app/ui/screens/review/widgets/rating_summary.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/display/async_state_view.dart';
import 'package:klean_app/ui/widgets/actions/button.dart';
import 'package:provider/provider.dart';

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({
    super.key,
    required this.restaurantId,
    this.restaurantName = 'Reviews',
  });

  final String restaurantId;
  final String restaurantName;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ReviewViewModel(restaurantId),
      child: Consumer<ReviewViewModel>(
        builder: (context, vm, _) {
          return Scaffold(
            appBar: AppBar(
              title: Text(
                'Reviews',
                style: KleanTextStyles.heading.copyWith(
                  color: KleanColors.textPrimary,
                ),
              ),
              backgroundColor: KleanColors.surface,
            ),
            body: _buildBody(context, vm),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, ReviewViewModel vm) {
    if (vm.isLoading) return const KleanLoader();

    if (vm.errorMessage != null) {
      return KleanErrorView(
        message: vm.errorMessage!,
        onRetry: vm.fetchReviews,
      );
    }

    return RefreshIndicator(
      onRefresh: vm.fetchReviews,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(KleanSpacings.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RatingSummary(
                averageRating: vm.averageRating,
                totalReviews: vm.reviews.length,
                starDistribution: vm.starDistribution,
              ),
              Padding(
                padding: const EdgeInsets.all(KleanSpacings.m),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Reviews',
                      style: KleanTextStyles.body.copyWith(
                        color: KleanColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    AppButton(
                      text: 'Add review',
                      onPressed: () async {
                        final posted = await context.push<bool>(
                          AppRouter.addReview,
                          extra: {
                            'restaurantName': restaurantName,
                            'restaurantId': restaurantId,
                          },
                        );

                        if (posted == true && context.mounted) {
                          unawaited(vm.fetchReviews());
                        }
                      },
                      type: ButtonType.text,
                    ),
                  ],
                ),
              ),
              if (vm.reviews.isEmpty)
                const KleanEmptyView(
                  message:
                      'No reviews yet. Be the first to review this restaurant.',
                )
              else
                ...vm.reviews.map(
                  (r) => ReviewTile(
                    reviewContent: r.comment,
                    reviewRating: r.rating.toDouble(),
                    name: r.userName,
                    avatarImageUrl: r.userAvatarUrl,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
