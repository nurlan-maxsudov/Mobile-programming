import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/product_api.dart';
import '../data/product_cache.dart';
import '../models/product_page.dart';
import 'products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit(this._api, {this.cache}) : super(const ProductsLoading());

  final ProductApi _api;
  final ProductCache? cache;
  String? _category;
  int _request = 0;

  Future<void> selectCategory(String? category) {
    _category = category;
    return load();
  }

  Future<ProductPage> _fetch(String? category, {int skip = 0}) =>
      category == null
      ? _api.getProducts(skip: skip)
      : _api.getCategoryProducts(category, skip: skip);

  Future<void> load() async {
    final request = ++_request;
    final category = _category;
    emit(const ProductsLoading());
    try {
      final page = await _fetch(category);
      if (isClosed || request != _request) return;
      emit(ProductsLoaded(page.products, total: page.total));
      await cache?.save(category, page);
    } on ApiException catch (error) {
      if (isClosed || request != _request) return;
      final saved = await cache?.read(category);
      if (!isClosed && request == _request) {
        emit(
          saved == null
              ? ProductsError(error.message)
              : ProductsLoaded(
                  saved.products,
                  total: saved.total,
                  isOffline: true,
                ),
        );
      }
    }
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! ProductsLoaded ||
        !current.hasMore ||
        current.isLoadingMore) {
      return;
    }
    final request = ++_request;
    final category = _category;
    emit(
      ProductsLoaded(
        current.products,
        total: current.total,
        isLoadingMore: true,
      ),
    );
    try {
      final page = await _fetch(category, skip: current.products.length);
      if (isClosed || request != _request) return;
      emit(
        ProductsLoaded([
          ...current.products,
          ...page.products,
        ], total: page.total),
      );
      await cache?.save(
        category,
        ProductPage(
          products: [...current.products, ...page.products],
          total: page.total,
          skip: 0,
          limit: current.products.length + page.products.length,
        ),
      );
    } on ApiException catch (error) {
      if (!isClosed && request == _request) {
        emit(
          ProductsLoaded(
            current.products,
            total: current.total,
            loadMoreError: error.message,
          ),
        );
      }
    }
  }
}
