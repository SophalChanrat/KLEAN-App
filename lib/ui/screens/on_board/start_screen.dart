import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/router/app_router.dart';
import 'package:klean_app/ui/screens/on_board/widgets/indicator.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/actions/button.dart';
import 'package:klean_app/ui/widgets/display/circle_image.dart';

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  int currentPage = 0;
  final List<Map<String, String>> pages = [
    {
      'title': 'Discover Restaurants Nearby',
      'description': 'Discover food spots based on your location instantly.',
      'image': 'assets/images/circle_image/circle1.jpg',
    },
    {
      'title': 'Order Food Online',
      'description': 'Order your favorite meals from local restaurants.',
      'image': 'assets/images/circle_image/circle1.jpg',
    },
  ];

  // Positions relative to the 220x220 big circle surface
  static const List<List<Map<String, double?>>> _overlayPositions = [
    // Page 0 positions
    [
      {'top': 10, 'left': -15}, // Top left (on the edge)
      {'top': 15, 'right': -10}, // Top right (on the edge)
      {'bottom': 20, 'right': -15}, // Bottom right (on the edge)
    ],
    // Page 1 positions
    [
      {'top': -10, 'right': 40}, // Top middle-right
      {'bottom': 60, 'left': -20}, // Middle left
      {'bottom': -5, 'right': 10}, // Bottom right
    ],
  ];

  void onContinue() {
    if (currentPage < pages.length - 1) {
      setState(() {
        currentPage++;
      });
    } else {
      // Navigate to login screen
      context.push(AppRouter.login);
    }
  }

  ///Check condition of authurization and valid token

  List<Widget> _buildOverlays(String imageUrl) {
    final positions = _overlayPositions[currentPage];
    const double smallSize = 45;
    const duration = Duration(milliseconds: 500);
    const curve = Curves.easeInOut;

    return List.generate(positions.length, (i) {
      final pos = positions[i];
      return AnimatedPositioned(
        duration: duration,
        curve: curve,
        top: pos['top'],
        left: pos['left'],
        right: pos['right'],
        bottom: pos['bottom'],
        child: CircleImage(imageUrl: imageUrl, size: smallSize),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final page = pages[currentPage];

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: CircleImage(
                imageUrl: page['image']!,
                size: 220,
                overlay: _buildOverlays(page['image']!),
              ),
            ),
            const SizedBox(height: 30),
            Text(
              page['title']!,
              style: KleanTextStyles.heading,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              page['description']!,
              style: KleanTextStyles.body.copyWith(
                color: KleanColors.textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            Indicator(currentIndex: currentPage, totalPages: pages.length),
            const SizedBox(height: 30),
            AppButton(text: 'Continue', onPressed: onContinue),
            const SizedBox(height: 12),
            AppButton(
              text: 'Sign in',
              onPressed: () => context.push(AppRouter.login),
              type: ButtonType.secondary,
            ),
          ],
        ),
      ),
    );
  }
}
