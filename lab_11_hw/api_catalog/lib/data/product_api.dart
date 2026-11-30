import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';
import '../models/product_page.dart';
import '../models/created_product.dart';

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ProductApi {
  ProductApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _host = 'dummyjson.com';

  Future<ProductPage> getProducts({int limit = 20, int skip = 0}) async {
    final uri = Uri.https(_host, '/products', {
      'limit': '$limit',
      'skip': '$skip',
    });
    return ProductPage.fromJson(await _get(uri));
  }

  Future<Product> getProduct(int id) async {
    final uri = Uri.https(_host, '/products/$id');
    return Product.fromJson(await _get(uri));
  }

  Future<ProductPage> search(String query) async {
    final uri = Uri.https(_host, '/products/search', {'q': query});
    return ProductPage.fromJson(await _get(uri));
  }

  Future<List<String>> getCategories() async {
    final json = await _request(Uri.https(_host, '/products/category-list'));
    if (json is! List || json.any((item) => item is! String)) {
      throw const ApiException('The server sent an invalid category list.');
    }
    return json.cast<String>();
  }

  Future<ProductPage> getCategoryProducts(
    String category, {
    int limit = 20,
    int skip = 0,
  }) async {
    final uri = Uri.https(_host, '/products/category/$category', {
      'limit': '$limit',
      'skip': '$skip',
    });
    return ProductPage.fromJson(await _get(uri));
  }

  Future<CreatedProduct> addProduct({
    required String title,
    required double price,
    required String description,
  }) async {
    final json = await _request(
      Uri.https(_host, '/products/add'),
      body: {'title': title, 'price': price, 'description': description},
    );
    if (json is! Map<String, dynamic>) {
      throw const ApiException('The server sent an invalid product response.');
    }
    return CreatedProduct.fromJson(json);
  }

  Future<Map<String, dynamic>> _get(Uri uri) async {
    final json = await _request(uri);
    if (json is! Map<String, dynamic>) {
      throw const ApiException(
        'The server sent an invalid response. Please try again.',
      );
    }
    return json;
  }

  Future<Object?> _request(Uri uri, {Map<String, dynamic>? body}) async {
    try {
      final request = body == null
          ? _client.get(uri)
          : _client.post(
              uri,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(body),
            );
      final response = await request.timeout(const Duration(seconds: 10));
      if (response.statusCode != 200 &&
          !(body != null && response.statusCode == 201)) {
        throw ApiException(
          'The server returned an error (${response.statusCode}). Please try again.',
        );
      }
      return jsonDecode(response.body);
    } on TimeoutException {
      throw const ApiException('The request took too long. Please try again.');
    } on http.ClientException {
      throw const ApiException(
        'Could not connect to the server. Check your internet connection and try again.',
      );
    } on FormatException {
      throw const ApiException(
        'The server sent an invalid response. Please try again.',
      );
    }
  }

  void close() => _client.close();
}
