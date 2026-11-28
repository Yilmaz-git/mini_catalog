import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../models/product.dart';
import 'api_config.dart';

/// Where the products came from (shown as a small note on the screen).
enum ProductSource { remote, local }

class ProductLoadResult {
  const ProductLoadResult(this.products, this.source);

  final List<Product> products;
  final ProductSource source;
}

/// Loads the product data.
/// 1. If [ApiConfig.useRemoteProducts] is true, it tries to download the JSON
///    from wantapi.com. To avoid extra packages, Dart's own dart:io HttpClient
///    is used instead of the http package.
/// 2. If there is no internet, no response, or the response cannot be parsed,
///    the simulation data in assets/data/products.json is used.
class ProductRepository {
  Future<ProductLoadResult> loadProducts() async {
    if (ApiConfig.useRemoteProducts && !kIsWeb) {
      try {
        final remote = await _fetchRemote();
        if (remote.isNotEmpty) {
          return ProductLoadResult(remote, ProductSource.remote);
        }
      } catch (error) {
        debugPrint('Could not load remote data, using local JSON: $error');
      }
    }
    final local = await _loadLocal();
    return ProductLoadResult(local, ProductSource.local);
  }

  Future<List<Product>> _loadLocal() async {
    final raw = await rootBundle.loadString(ApiConfig.localProductsAsset);
    return parseProducts(raw);
  }

  Future<List<Product>> _fetchRemote() async {
    final uri = Uri.parse(ApiConfig.productsUrl);
    final client = HttpClient()..connectionTimeout = ApiConfig.timeout;
    try {
      final request = await client.getUrl(uri).timeout(ApiConfig.timeout);
      final response = await request.close().timeout(ApiConfig.timeout);
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('HTTP ${response.statusCode}', uri: uri);
      }
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(ApiConfig.timeout);
      return parseProducts(body)
          .map((p) => p.copyWith(image: _absoluteImageUrl(p.image, uri)))
          .toList();
    } finally {
      client.close(force: true);
    }
  }

  /// If the API gives a relative image path like "images/1.png",
  /// turn it into a full web address.
  static String _absoluteImageUrl(String image, Uri base) {
    if (image.isEmpty ||
        image.startsWith('http') ||
        image.startsWith('assets/')) {
      return image;
    }
    return base.resolve(image).toString();
  }

  /// Converts JSON text into a list of products.
  /// Accepts both `[ {...}, {...} ]` and `{ "products": [ ... ] }`.
  static List<Product> parseProducts(String raw) {
    final Object? decoded = jsonDecode(raw);

    List<dynamic> items = const <dynamic>[];
    if (decoded is List) {
      items = decoded;
    } else if (decoded is Map<String, dynamic>) {
      final inner = decoded['products'] ?? decoded['data'] ?? decoded['items'];
      if (inner is List) items = inner;
    }

    return items
        .whereType<Map<String, dynamic>>()
        .map(Product.fromJson)
        .where((p) => p.isValid)
        .toList();
  }
}