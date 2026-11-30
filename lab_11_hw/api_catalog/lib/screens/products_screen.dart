import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/products_cubit.dart';
import '../cubit/products_state.dart';
import '../widgets/product_tile.dart';
import '../widgets/category_filters.dart';
import 'add_product_screen.dart';
import 'details_screen.dart';
import 'search_screen.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            tooltip: 'Add product',
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AddProductScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SearchScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          const CategoryFilters(),
          Expanded(
            child: BlocBuilder<ProductsCubit, ProductsState>(
              builder: (context, state) => switch (state) {
                ProductsLoading() => const Center(
                  child: CircularProgressIndicator(),
                ),
                ProductsError(:final message) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(message, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () => context.read<ProductsCubit>().load(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
                ProductsLoaded() => Column(
                  children: [
                    if (state.isOffline)
                      MaterialBanner(
                        content: const Text(
                          'Offline copy - showing saved products. Images and details may be unavailable.',
                        ),
                        leading: const Icon(Icons.offline_bolt_outlined),
                        actions: [
                          TextButton(
                            onPressed: context.read<ProductsCubit>().load,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: context.read<ProductsCubit>().load,
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: state.products.isEmpty
                              ? 1
                              : state.products.length + 1,
                          itemBuilder: (context, index) {
                            if (state.products.isEmpty) {
                              return const Padding(
                                padding: EdgeInsets.all(24),
                                child: Center(
                                  child: Text('No products found.'),
                                ),
                              );
                            }
                            if (index < state.products.length) {
                              final product = state.products[index];
                              return ProductTile(
                                product,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        DetailsScreen(productId: product.id),
                                  ),
                                ),
                              );
                            }
                            if (!state.hasMore) return const SizedBox.shrink();
                            return Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                children: [
                                  if (state.loadMoreError != null)
                                    Text(
                                      state.loadMoreError!,
                                      textAlign: TextAlign.center,
                                    ),
                                  TextButton(
                                    onPressed: state.isLoadingMore
                                        ? null
                                        : context
                                              .read<ProductsCubit>()
                                              .loadMore,
                                    child: Text(
                                      state.isLoadingMore
                                          ? 'Loading...'
                                          : '${state.loadMoreError == null ? 'Load more' : 'Retry'} (${state.products.length} of ${state.total})',
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}
