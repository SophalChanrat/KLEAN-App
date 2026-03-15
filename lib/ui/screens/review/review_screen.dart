import 'package:flutter/material.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/review_tile.dart';
import 'package:klean_app/ui/screens/review/widgets/rate_and_review.dart';
import 'package:klean_app/ui/screens/review/widgets/rating_summary.dart';
import 'package:klean_app/ui/screens/review/widgets/review_history.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/actions/button.dart';

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Reviews",
          style: KleanTextStyles.heading.copyWith(
            color: KleanColors.textPrimary,
          ),
        ),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(KleanSpacings.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RatingSummary(
                averageRating: 4.6,
                totalReviews: 120,
                starDistribution: [0.1, 0.2, 0.3, 0.25, 0.15],
              ),
              ReviewTile(
                reviewContent: "Hh",
                reviewRating: 4.5,
                hasTrailing: true,
              ),
              ReviewTile(
                reviewContent: "Hh",
                reviewRating: 4.5,
                hasTrailing: true,
              ),
              Padding(
                padding: const EdgeInsets.only(left: KleanSpacings.m),
                child: Text(
                  "Rate and Review",
                  style: KleanTextStyles.body.copyWith(
                    color: KleanColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(height: KleanSpacings.s),
              RateAndReview(),
              Padding(
                padding: const EdgeInsets.all(KleanSpacings.m),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Reviews",
                      style: KleanTextStyles.body.copyWith(
                        color: KleanColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    AppButton(
                      text: "Add review",
                      onPressed: () {},
                      type: ButtonType.text,
                    ),
                  ],
                ),
              ),
              ReviewHistory(),
              ReviewHistory(),
              ReviewHistory(),
            ],
          ),
        ),
      ),
    );
  }
}
