import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:api_catalog/bloc/search_bloc.dart';
import 'package:api_catalog/bloc/search_event.dart';
import 'package:api_catalog/bloc/search_state.dart';
import 'package:api_catalog/data/product_api.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final fixture = jsonDecode(
    File('test/fixtures/product.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  http.Response page(String title) => http.Response(
    jsonEncode({
      'products': [
        {...fixture, 'title': title},
      ],
      'total': 1,
      'skip': 0,
      'limit': 30,
    }),
    200,
  );

  blocTest<SearchBloc, SearchState>(
    'submitting phone emits loading then results',
    build: () {
      final api = ProductApi(
        client: MockClient((request) async {
          expect(request.url.path, '/products/search');
          expect(request.url.queryParameters, {'q': 'phone'});
          return page('Phone');
        }),
      );
      addTearDown(api.close);
      return SearchBloc(api);
    },
    act: (bloc) => bloc.add(const SearchSubmitted('phone')),
    expect: () => [
      isA<SearchLoading>(),
      isA<SearchResults>().having(
        (state) => state.products.single.title,
        'title',
        'Phone',
      ),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'submitting whitespace emits only idle without a request',
    build: () {
      final api = ProductApi(
        client: MockClient((_) async {
          fail('A blank search must not send an HTTP request.');
        }),
      );
      addTearDown(api.close);
      return SearchBloc(api);
    },
    act: (bloc) => bloc.add(const SearchSubmitted(' ')),
    expect: () => [isA<SearchIdle>()],
  );

  test('a late phone response cannot replace laptop results', () async {
    final phoneStarted = Completer<void>();
    final phoneResponse = Completer<http.Response>();
    final api = ProductApi(
      client: MockClient((request) async {
        if (request.url.queryParameters['q'] == 'phone') {
          phoneStarted.complete();
          return phoneResponse.future;
        }
        expect(request.url.queryParameters['q'], 'laptop');
        return page('Laptop');
      }),
    );
    final bloc = SearchBloc(api);
    addTearDown(api.close);
    addTearDown(bloc.close);
    final resultTitles = <String>[];
    final subscription = bloc.stream.listen((state) {
      if (state is SearchResults) resultTitles.add(state.products.single.title);
    });
    addTearDown(subscription.cancel);

    bloc.add(const SearchSubmitted('phone'));
    await phoneStarted.future;
    final laptopReady = bloc.stream.firstWhere(
      (state) => state is SearchResults,
    );
    bloc.add(const SearchSubmitted('laptop'));
    await laptopReady;
    phoneResponse.complete(page('Phone'));
    await Future<void>.delayed(Duration.zero);

    expect((bloc.state as SearchResults).products.single.title, 'Laptop');
    expect(resultTitles, ['Laptop']);
  });

  test(
    'clearing a pending search keeps idle after its response arrives',
    () async {
      final started = Completer<void>();
      final response = Completer<http.Response>();
      final api = ProductApi(
        client: MockClient((_) async {
          started.complete();
          return response.future;
        }),
      );
      final bloc = SearchBloc(api);
      addTearDown(api.close);
      addTearDown(bloc.close);

      bloc.add(const SearchSubmitted('phone'));
      await started.future;
      final cleared = bloc.stream.firstWhere((state) => state is SearchIdle);
      bloc.add(const SearchCleared());
      await cleared;
      response.complete(page('Phone'));
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state, isA<SearchIdle>());
    },
  );
}
