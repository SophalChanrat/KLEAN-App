import 'package:flutter/material.dart';
import 'package:klean_app/ui/screens/login_signup/indicator.dart';
import 'package:klean_app/ui/screens/login_signup/signup.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/actions/button.dart';
import 'package:klean_app/ui/widgets/display/circle_image.dart';

class StartScreen extends StatefulWidget {
  final String title;
  final String description;

  const StartScreen({super.key, required this.title, required this.description});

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
      'image': 'assets/images/circle_image/circle2.jpg',
    },
  ];

  void onContinue() {
    if (currentPage < pages.length - 1) {
      setState(() {
        currentPage++;
      });
    } else {
      
    }
  }

  @override
  Widget build(BuildContext context) {
    final page = pages[currentPage];

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),

            CircleImage(
              imageUrl: page['image']!,
              size: 220,
            ),

            const SizedBox(height: 32),

            Text(
              page['title']!,
              style: KleanTextStyles.heading,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 12),

            Text(
              page['description']!,
              style: KleanTextStyles.body.copyWith(
                color: Colors.grey,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 24),

            Indicator(currentIndex: currentPage, totalPages: pages.length,),

            const Spacer(),

            AppButton(
              text: 'Continue',
              onPressed: onContinue,
            ),

            const SizedBox(height: 12),

            AppButton(
              text: 'Sign in',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => Signup()),
                );
              },
              type: ButtonType.secondary,
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
