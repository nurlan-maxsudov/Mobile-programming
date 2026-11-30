import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:api_catalog/cubit/add_product_cubit.dart';
import 'package:api_catalog/cubit/categories_cubit.dart';
import 'package:api_catalog/cubit/products_cubit.dart';
import 'package:api_catalog/cubit/products_state.dart';
import 'package:api_catalog/data/product_api.dart';
import 'package:api_catalog/data/product_cache.dart';
import 'package:api_catalog/models/product_page.dart';
import 'package:api_catalog/models/review.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MemoryPreferences implements SharedPreferencesAsync {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  final values = <String, String>{};
  @override
  Future<String?> getString(String key) async => values[key];
  @override
  Future<void> setString(String key, String value) async {
    values[key] = value;
  }
}

void main() {
  final fixture = jsonDecode(
    File('test/fixtures/product.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  Map<String, dynamic> page({
    String title = 'Mascara',
    int skip = 0,
    int total = 1,
  }) => {
    'products': [
      {...fixture, 'title': title, 'id': skip + 1},
    ],
    'total': total,
    'skip': skip,
    'limit': 20,
  };

  test('categories load, select, and expose request failures', () async {
    var fail = false;
    final api = ProductApi(
      client: MockClient((request) async {
        expect(request.url.path, '/products/category-list');
        return fail
            ? http.Response('failure', 500)
            : http.Response('["beauty","furniture"]', 200);
      }),
    );
    final cubit = CategoriesCubit(api);
    addTearDown(api.close);
    addTearDown(cubit.close);
    await cubit.load();
    expect((cubit.state as CategoriesLoaded).categories, [
      'beauty',
      'furniture',
    ]);
    cubit.select('beauty');
    expect((cubit.state as CategoriesLoaded).selected, 'beauty');
    fail = true;
    await cubit.load();
    expect(cubit.state, isA<CategoriesError>());
  });

  test(
    'category selection, pagination, refresh and All use correct endpoints',
    () async {
      final requests = <Uri>[];
      final api = ProductApi(
        client: MockClient((request) async {
          requests.add(request.url);
          final skip = int.parse(request.url.queryParameters['skip']!);
          return http.Response(jsonEncode(page(skip: skip, total: 2)), 200);
        }),
      );
      final cubit = ProductsCubit(api);
      addTearDown(api.close);
      addTearDown(cubit.close);
      await cubit.selectCategory('beauty');
      await cubit.loadMore();
      expect((cubit.state as ProductsLoaded).products.length, 2);
      await cubit.load();
      await cubit.selectCategory(null);
      expect(requests.map((uri) => uri.path), [
        '/products/category/beauty',
        '/products/category/beauty',
        '/products/category/beauty',
        '/products',
      ]);
      expect(requests.map((uri) => uri.queryParameters['skip']), [
        '0',
        '1',
        '0',
        '0',
      ]);
    },
  );

  test(
    'an older category response cannot overwrite the selected category',
    () async {
      final oldResponse = Completer<http.Response>();
      final api = ProductApi(
        client: MockClient(
          (request) async => request.url.path.endsWith('beauty')
              ? oldResponse.future
              : http.Response(jsonEncode(page(title: 'Chair')), 200),
        ),
      );
      final cubit = ProductsCubit(api);
      addTearDown(api.close);
      addTearDown(cubit.close);
      final oldLoad = cubit.selectCategory('beauty');
      await cubit.selectCategory('furniture');
      oldResponse.complete(http.Response(jsonEncode(page()), 200));
      await oldLoad;
      expect((cubit.state as ProductsLoaded).products.single.title, 'Chair');
    },
  );

  test(
    'persisted JSON survives a new cache instance and restores an offline page',
    () async {
      final preferences = MemoryPreferences();
      final cache = PreferencesProductCache(preferences: preferences);
      var online = true;
      final api = ProductApi(
        client: MockClient((_) async {
          if (!online) throw http.ClientException('offline');
          return http.Response(jsonEncode(page(total: 2)), 200);
        }),
      );
      final cubit = ProductsCubit(api, cache: cache);
      addTearDown(api.close);
      addTearDown(cubit.close);
      await cubit.load();
      expect((cubit.state as ProductsLoaded).isOffline, isFalse);
      online = false;
      final reopened = ProductsCubit(
        api,
        cache: PreferencesProductCache(preferences: preferences),
      );
      addTearDown(reopened.close);
      await reopened.load();
      final state = reopened.state as ProductsLoaded;
      expect(state.isOffline, isTrue);
      expect(state.products.single.title, 'Mascara');
      expect(state.products.single.reviews, isNotEmpty);
      expect(state.hasMore, isFalse);
      await reopened.selectCategory('furniture');
      expect(reopened.state, isA<ProductsError>());
      online = true;
      await reopened.selectCategory(null);
      expect((reopened.state as ProductsLoaded).isOffline, isFalse);
    },
  );

  test('corrupt cached data is ignored and model JSON round-trips', () async {
    final preferences = MemoryPreferences();
    final cache = PreferencesProductCache(preferences: preferences);
    final original = ProductPage.fromJson(page());
    await cache.save(null, original);
    expect((await cache.read(null))!.toJson(), original.toJson());
    preferences.values.updateAll((_, _) => '{broken');
    expect(await cache.read(null), isNull);
  });

  test('POST sends JSON and displays the returned product; duplicate submits are ignored', () async {
    var requests = 0;
    final response = Completer<http.Response>();
    final api = ProductApi(
      client: MockClient((request) async {
        requests++;
        expect(request.method, 'POST');
        expect(request.url.path, '/products/add');
        expect(request.headers['content-type'], 'application/json');
        expect(jsonDecode(request.body), {
          'title': 'Notebook',
          'price': 3.5,
          'description': 'Paper notebook',
        });
        return response.future;
      }),
    );
    final cubit = AddProductCubit(api);
    addTearDown(api.close);
    addTearDown(cubit.close);
    final save = cubit.submit(
      title: 'Notebook',
      price: 3.5,
      description: 'Paper notebook',
    );
    expect(cubit.state, isA<AddProductSaving>());
    await cubit.submit(
      title: 'Notebook',
      price: 3.5,
      description: 'Paper notebook',
    );
    response.complete(
      http.Response(
        '{"id":999,"title":"Notebook","price":3.5,"description":"Paper notebook"}',
        201,
      ),
    );
    await save;
    expect(requests, 1);
    expect((cubit.state as AddProductSuccess).product.id, 999);
  });

  test('failed product submission can be retried', () async {
    var fail = true;
    final api = ProductApi(
      client: MockClient(
        (_) async => fail
            ? http.Response('error', 500)
            : http.Response(
                '{"id":999,"title":"Test","price":1,"description":"Test"}',
                201,
              ),
      ),
    );
    final cubit = AddProductCubit(api);
    addTearDown(api.close);
    addTearDown(cubit.close);
    await cubit.submit(title: 'Test', price: 1, description: 'Test');
    expect(cubit.state, isA<AddProductError>());
    fail = false;
    await cubit.submit(title: 'Test', price: 1, description: 'Test');
    expect(cubit.state, isA<AddProductSuccess>());
  });

  test(
    'generated Review parser matches the original hand-written field mapping',
    () {
      final json = (fixture['reviews'] as List).first as Map<String, dynamic>;
      final review = Review.fromJson(json);
      expect(review.rating, json['rating']);
      expect(review.comment, json['comment']);
      expect(review.reviewerName, json['reviewerName']);
      expect(review.date, DateTime.parse(json['date'] as String));
      expect(Review.fromJson(review.toJson()).toJson(), review.toJson());
    },
  );
}
