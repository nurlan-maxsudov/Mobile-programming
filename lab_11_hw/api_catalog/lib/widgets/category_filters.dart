import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/categories_cubit.dart';
import '../cubit/products_cubit.dart';

class CategoryFilters extends StatelessWidget {
  const CategoryFilters({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<CategoriesCubit, CategoriesState>(
        builder: (context, state) => switch (state) {
          CategoriesLoading() => const LinearProgressIndicator(),
          CategoriesError(:final message) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(child: Text('Categories unavailable. $message')),
                TextButton(
                  onPressed: context.read<CategoriesCubit>().load,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
          CategoriesLoaded() => SizedBox(
            height: 60,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              scrollDirection: Axis.horizontal,
              itemCount: state.categories.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = index == 0
                    ? null
                    : state.categories[index - 1];
                return ChoiceChip(
                  label: Text(category?.replaceAll('-', ' ') ?? 'All'),
                  selected: state.selected == category,
                  onSelected: (_) {
                    if (state.selected == category) return;
                    context.read<CategoriesCubit>().select(category);
                    context.read<ProductsCubit>().selectCategory(category);
                  },
                );
              },
            ),
          ),
        },
      );
}
