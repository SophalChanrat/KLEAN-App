import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/ui/screens/add_review/viewmodels/add_review_viewmodel.dart';
import 'package:klean_app/ui/screens/add_review/widgets/add_review_header.dart';
import 'package:klean_app/ui/screens/add_review/widgets/review_post_success_dialog.dart';
import 'package:klean_app/ui/screens/add_review/widgets/review_input_field.dart';
import 'package:klean_app/ui/screens/add_review/widgets/reviewer_info_tile.dart';
import 'package:klean_app/ui/screens/add_review/widgets/star_rating_input.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/actions/button.dart';
import 'package:provider/provider.dart';

class AddReviewScreen extends StatefulWidget {
  const AddReviewScreen({
    super.key,
    this.restaurantId,
    this.menuId,
    this.restaurantName = 'Vegan Restaurant',
    this.reviewerName = 'Sok Kun',
    this.reviewerImagePath = 'assets/images/circle_image/circle1.jpg',
  });

  final String? restaurantId;
  final String? menuId;
  final String restaurantName;
  final String reviewerName;
  final String reviewerImagePath;

  @override
  State<AddReviewScreen> createState() => _AddReviewScreenState();
}

class _AddReviewScreenState extends State<AddReviewScreen> {
  final TextEditingController _reviewController = TextEditingController();
  late final AddReviewViewModel _vm;
  int _rating = 0;

  @override
  void initState() {
    super.initState();
    _vm = AddReviewViewModel();
    _vm.loadCurrentUserProfile();
  }

  @override
  void dispose() {
    _reviewController.dispose();
    _vm.dispose();
    super.dispose();
  }

  void _onRatingChanged(int value) {
    setState(() {
      _rating = value;
    });
  }

  void _onPostReview(AddReviewViewModel vm) {
    final restaurantId = widget.restaurantId;
    if (restaurantId == null || restaurantId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Restaurant ID is missing. Cannot post review.'),
        ),
      );
      return;
    }

    final comment = _reviewController.text.trim();
    if (comment.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please write your review before posting.'),
        ),
      );
      return;
    }

    vm
        .submitReview(
          restaurantId: restaurantId,
          menuId: widget.menuId,
          rating: _rating,
          comment: comment,
        )
        .then((success) {
          if (!mounted) return;
          if (!success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(vm.errorMessage ?? 'Failed to post review.'),
              ),
            );
            return;
          }

          showDialog<void>(
            context: context,
            barrierDismissible: false,
            barrierColor: Colors.black26,
            builder: (dialogContext) => ReviewPostSuccessDialog(
              onBack: () {
                Navigator.of(dialogContext).pop();
                context.pop(true);
              },
            ),
          );
        });
  }

  @override
  Widget build(BuildContext context) {
    final bool canPost = _rating > 0;

    return ChangeNotifierProvider<AddReviewViewModel>.value(
      value: _vm,
      child: Consumer<AddReviewViewModel>(
        builder: (context, vm, _) {
          return Scaffold(
            appBar: AddReviewHeader(title: widget.restaurantName),
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(KleanSpacings.l),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ReviewerInfoTile(
                      reviewerName: vm.reviewerName.isEmpty
                          ? widget.reviewerName
                          : vm.reviewerName,
                      avatarImageUrl: vm.reviewerAvatarUrl,
                      avatarImagePath: widget.reviewerImagePath,
                    ),
                    const SizedBox(height: KleanSpacings.xl),
                    StarRatingInput(
                      rating: _rating,
                      onRatingChanged: _onRatingChanged,
                    ),
                    const SizedBox(height: KleanSpacings.l),
                    ReviewInputField(
                      controller: _reviewController,
                      enabled: canPost,
                    ),
                    const Spacer(),
                    if (canPost)
                      AppButton(
                        text: vm.isSubmitting ? 'Posting...' : 'Post',
                        onPressed: vm.isSubmitting
                            ? () {}
                            : () => _onPostReview(vm),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
