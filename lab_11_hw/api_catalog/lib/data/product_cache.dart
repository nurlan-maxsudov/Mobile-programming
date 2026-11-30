import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/product_page.dart';

abstract interface class ProductCache {
  Future<ProductPage?> read(String? category);
  Future<void> save(String? category, ProductPage page);
}

class PreferencesProductCache implements ProductCache {
  PreferencesProductCache({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;
  String _key(String? category) => 'catalog.v1.${category ?? 'all'}';

  @override
  Future<ProductPage?> read(String? category) async {
    try {
      final raw = await _preferences.getString(_key(category));
      if (raw == null) return null;
      return ProductPage.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      // Missing, corrupt, or unavailable storage must not hide the API error.
      return null;
    }
  }

  @override
  Future<void> save(String? category, ProductPage page) async {
    try {
      await _preferences.setString(_key(category), jsonEncode(page.toJson()));
    } catch (_) {
      // A cache failure must not discard successfully loaded live products.
    }
  }
}
