import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/ui/screens/add_review/widgets/add_review_header.dart';
import 'package:klean_app/ui/screens/add_review/widgets/review_post_success_dialog.dart';
import 'package:klean_app/ui/screens/add_review/widgets/review_input_field.dart';
import 'package:klean_app/ui/screens/add_review/widgets/reviewer_info_tile.dart';
import 'package:klean_app/ui/screens/add_review/widgets/star_rating_input.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/actions/button.dart';

class AddReviewScreen extends StatefulWidget {
  const AddReviewScreen({
    super.key,
    this.restaurantName = 'Vegan Restaurant',
    this.reviewerName = 'Sok Kun',
    this.reviewerImagePath = 'assets/images/circle_image/circle1.jpg',
  });

  final String restaurantName;
  final String reviewerName;
  final String reviewerImagePath;

  @override
  State<AddReviewScreen> createState() => _AddReviewScreenState();
}

class _AddReviewScreenState extends State<AddReviewScreen> {
  final TextEditingController _reviewController = TextEditingController();
  int _rating = 0;

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  void _onRatingChanged(int value) {
    setState(() {
      _rating = value;
    });
  }

  void _onPostReview() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black26,
      builder: (dialogContext) => ReviewPostSuccessDialog(
        onBack: () {
          Navigator.of(dialogContext).pop();
          context.pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool canPost = _rating > 0;

    return Scaffold(
      appBar: AddReviewHeader(title: widget.restaurantName),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(KleanSpacings.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ReviewerInfoTile(
                reviewerName: widget.reviewerName,
                avatarImagePath: widget.reviewerImagePath,
              ),
              const SizedBox(height: KleanSpacings.xl),
              StarRatingInput(
                rating: _rating,
                onRatingChanged: _onRatingChanged,
              ),
              const SizedBox(height: KleanSpacings.l),
              ReviewInputField(controller: _reviewController, enabled: canPost),
              const Spacer(),
              if (canPost) AppButton(text: 'Post', onPressed: _onPostReview),
            ],
          ),
        ),
      ),
    );
  }
}
