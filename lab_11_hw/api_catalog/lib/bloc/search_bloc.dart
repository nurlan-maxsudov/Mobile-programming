import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/product_api.dart';
import 'search_event.dart';
import 'search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(this._api) : super(const SearchIdle()) {
    // One event handler lets clearing cancel an outstanding search too.
    on<SearchEvent>(_onEvent, transformer: restartable());
  }

  final ProductApi _api;

  Future<void> _onEvent(SearchEvent event, Emitter<SearchState> emit) async {
    final query = switch (event) {
      SearchSubmitted(:final query) => query.trim(),
      SearchCleared() => '',
    };
    if (query.isEmpty) {
      emit(const SearchIdle());
      return;
    }
    emit(const SearchLoading());
    try {
      final page = await _api.search(query);
      if (emit.isDone) return;
      emit(
        page.products.isEmpty
            ? SearchEmpty(query)
            : SearchResults(page.products),
      );
    } on ApiException catch (error) {
      if (!emit.isDone) emit(SearchError(error.message));
    }
  }
}
