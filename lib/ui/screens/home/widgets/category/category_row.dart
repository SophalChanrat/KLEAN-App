import 'package:flutter/material.dart';
import 'package:klean_app/models/category.dart';
import 'package:klean_app/ui/screens/home/widgets/category/category_tile.dart';
import 'package:klean_app/ui/screens/home/widgets/category/viewmodels/category_row_viewmodel.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:provider/provider.dart';

class CategoryRow extends StatelessWidget {
  const CategoryRow({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CategoryRowViewModel(),
      child: Consumer<CategoryRowViewModel>(
        builder: (context, vm, _) {
          if (vm.isLoading) {
            return const SizedBox(
              height: 96,
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            );
          }

          if (vm.errorMessage != null) {
            return SizedBox(
              height: 96,
              child: Center(
                child: Text(
                  vm.errorMessage!,
                  style: KleanTextStyles.label.copyWith(
                    color: KleanColors.textSecondary,
                  ),
                ),
              ),
            );
          }

          final List<Category> categories = vm.categories;
          if (categories.isEmpty) {
            return SizedBox(
              height: 96,
              child: Center(
                child: Text(
                  'No categories found',
                  style: KleanTextStyles.label.copyWith(
                    color: KleanColors.textSecondary,
                  ),
                ),
              ),
            );
          }

          return SizedBox(
            height: 96,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: KleanSpacings.s),
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 18),
              itemBuilder: (context, index) {
                final item = categories[index];
                return CategoryTile(
                  label: item.name,
                  assetPath: item.assetPath,
                  imageUrl: item.imageUrl,
                );
              },
            ),
          );
        },
      ),
    );
  }
}
