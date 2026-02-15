import 'package:flutter/material.dart';
import 'package:klean_app/ui/screens/home/widgets/category/category_tile.dart';
import 'package:klean_app/ui/theme/theme.dart';

class CategoryRow extends StatelessWidget {
	CategoryRow({super.key});

	final List<Map<String, String>> _categories = [
		{'label': 'Burger', 'asset': 'assets/images/burger.png'},
		{'label': 'Pizza', 'asset': 'assets/images/pizza.png'},
		{'label': 'Asian', 'asset': 'assets/images/asian.png'},
		{'label': 'Khmer', 'asset': 'assets/images/khmer_foods.png'},
		{'label': 'Coffee', 'asset': 'assets/images/coffee.png'},
		{'label': 'Western', 'asset': 'assets/images/western.png'},
	];

	@override
	Widget build(BuildContext context) {
		return SizedBox(
			height: 96,
			child: ListView.separated(
				scrollDirection: Axis.horizontal,
				padding: const EdgeInsets.symmetric(horizontal: KleanSpacings.s),
				itemCount: _categories.length,
				separatorBuilder: (_, __) => const SizedBox(width: 18),
				itemBuilder: (context, index) {
					final item = _categories[index];
					return CategoryTile(
						label: item['label']!,
						assetPath: item['asset']!,
					);
				},
			),
		);
	}
}
