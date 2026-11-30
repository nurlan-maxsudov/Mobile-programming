import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/product_api.dart';
import '../models/created_product.dart';

sealed class AddProductState {
  const AddProductState();
}

final class AddProductIdle extends AddProductState {
  const AddProductIdle();
}

final class AddProductSaving extends AddProductState {
  const AddProductSaving();
}

final class AddProductSuccess extends AddProductState {
  const AddProductSuccess(this.product);
  final CreatedProduct product;
}

final class AddProductError extends AddProductState {
  const AddProductError(this.message);
  final String message;
}

class AddProductCubit extends Cubit<AddProductState> {
  AddProductCubit(this._api) : super(const AddProductIdle());
  final ProductApi _api;

  Future<void> submit({
    required String title,
    required double price,
    required String description,
  }) async {
    if (state is AddProductSaving) return;
    emit(const AddProductSaving());
    try {
      final product = await _api.addProduct(
        title: title,
        price: price,
        description: description,
      );
      if (!isClosed) emit(AddProductSuccess(product));
    } on ApiException catch (error) {
      if (!isClosed) emit(AddProductError(error.message));
    }
  }
}
