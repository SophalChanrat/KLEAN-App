import 'package:flutter/material.dart';
import 'package:klean_app/models/category_model.dart';
import 'package:klean_app/ui/screens/home/widgets/category/category_tile.dart';
import 'package:klean_app/ui/screens/home/widgets/category/viewmodels/category_row_viewmodel.dart';
import 'package:klean_app/ui/theme/theme.dart';
import 'package:klean_app/ui/widgets/display/async_state_view.dart';
import 'package:provider/provider.dart';

class CategoryRow extends StatelessWidget {
  const CategoryRow({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CategoryRowViewModel(),
      child: Consumer<CategoryRowViewModel>(
        builder: (context, vm, _) {
          return SizedBox(
            height: 96,
            child: AsyncStateView<Category>(
              isLoading: vm.isLoading,
              error: vm.errorMessage,
              data: vm.categories,
              emptyMessage: 'No categories found',
              onRetry: vm.fetchCategories,
              compact: true,
              builder: (context, categories) => ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: KleanSpacings.s,
                ),
                itemCount: categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 18),
                itemBuilder: (context, index) {
                  final item = categories[index];
                  return CategoryTile(
                    label: item.name,
                    assetPath: item.assetPath,
                    imageUrl: item.imageUrl,
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
