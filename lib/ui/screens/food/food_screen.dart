import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/ui/screens/food/widgets/about.dart';
import 'package:klean_app/ui/screens/food/widgets/cook_time.dart';
import 'package:klean_app/ui/screens/restaurant_details/widgets/review.dart';

class FoodScreen extends StatelessWidget {
  const FoodScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    const bottomPanelHeightFactor = 0.62;
    final bottomPanelTop = screenHeight * (1 - bottomPanelHeightFactor);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F1F1),
      body: Stack(
        children: [
          SizedBox(
            height: 360,
            width: double.infinity,
            child: Image.network(
              'https://images.unsplash.com/photo-1546069901-ba9599a7e63c',
              fit: BoxFit.cover,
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
                  ),
                  _iconCircle(Icons.favorite_border),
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
                color: Color(0xFFF4F4F4),
                borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  About(),
                  CookTime(),
                  Review(reviews: []),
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
                color: const Color(0xFFF4F4F4),
                borderRadius: BorderRadius.circular(28),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: const Text(
                '\$2.00',
                style: TextStyle(
                  color: Color(0xFFF5B400),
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

  static Widget _iconCircle(IconData icon, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 36,
        width: 36,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: Colors.black87),
      ),
    );
  }
}
