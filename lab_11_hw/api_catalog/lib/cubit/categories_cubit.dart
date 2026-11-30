import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/product_api.dart';

sealed class CategoriesState {
  const CategoriesState();
}

final class CategoriesLoading extends CategoriesState {
  const CategoriesLoading();
}

final class CategoriesError extends CategoriesState {
  const CategoriesError(this.message);
  final String message;
}

final class CategoriesLoaded extends CategoriesState {
  const CategoriesLoaded(this.categories, {this.selected});
  final List<String> categories;
  final String? selected;
}

class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit(this._api) : super(const CategoriesLoading());
  final ProductApi _api;

  Future<void> load() async {
    emit(const CategoriesLoading());
    try {
      final categories = await _api.getCategories();
      if (!isClosed) emit(CategoriesLoaded(categories));
    } on ApiException catch (error) {
      if (!isClosed) emit(CategoriesError(error.message));
    }
  }

  void select(String? category) {
    final current = state;
    if (current is CategoriesLoaded) {
      emit(CategoriesLoaded(current.categories, selected: category));
    }
  }
}
