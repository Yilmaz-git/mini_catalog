/// Product data model.
/// Each product in the JSON is converted into this class (fromJson)
/// and can be converted back to JSON (toJson).
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    required this.price,
    required this.image,
    required this.category,
    this.specs = const <ProductSpec>[],
  });

  final int id;
  final String name;
  final String tagline;
  final String description;
  final double price;

  /// "assets/..." is shown with Image.asset, "http..." with Image.network.
  final String image;
  final String category;
  final List<ProductSpec> specs;

  /// JSON (Map) -> Product
  /// Different APIs may use different key names for the same data
  /// (e.g. "title" instead of "name"), so several keys are tried in order.
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: _asInt(json['id']),
      name: _firstText(json, const ['name', 'title', 'product_name']) ?? '',
      tagline: _firstText(
              json, const ['tagline', 'subtitle', 'slogan', 'short_description']) ??
          '',
      description:
          _firstText(json, const ['description', 'desc', 'details']) ?? '',
      price: _asDouble(json['price']),
      image: _firstText(json, const [
            'image',
            'image_url',
            'imageUrl',
            'thumbnail',
            'img',
            'photo',
          ]) ??
          '',
            category: _firstText(json, const ['category', 'type']) ?? _guessCategory(json),
      specs: ProductSpec.listFromJson(json['specs'] ?? json['specifications']),
    );
  }

  /// Product -> JSON (Map)
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'tagline': tagline,
      'description': description,
      'price': price,
      'category': category,
      'image': image,
      'specs': specs.map((s) => s.toJson()).toList(),
    };
  }

  Product copyWith({String? image}) {
    return Product(
      id: id,
      name: name,
      tagline: tagline,
      description: description,
      price: price,
      image: image ?? this.image,
      category: category,
      specs: specs,
    );
  }

  /// Does the product have enough data to be shown in the list?
  bool get isValid => name.isNotEmpty && price > 0;

  bool get isNetworkImage => image.startsWith('http');

  /// Example: 1599 -> "$1,599"
  String get formattedPrice => formatPrice(price);

  @override
  bool operator ==(Object other) => other is Product && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Product($id, $name, $price)';
}

/// A specification box on the detail page (e.g. Size: 3.3 in).
class ProductSpec {
  const ProductSpec({required this.label, required this.value});

  final String label;
  final String value;

  factory ProductSpec.fromJson(Map<String, dynamic> json) {
    return ProductSpec(
      label: _firstText(json, const ['label', 'name', 'key', 'title']) ?? '',
      value: _firstText(json, const ['value', 'val']) ?? '',
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'label': label,
        'value': value,
      };

  /// Accepts both a list [{label, value}] and a map {"Size": "3.3 in"}.
  /// Returns an empty list for anything else (null safety).
  static List<ProductSpec> listFromJson(Object? raw) {
    if (raw is List) {
      return raw
          .whereType<Map<String, dynamic>>()
          .map(ProductSpec.fromJson)
          .where((s) => s.label.isNotEmpty && s.value.isNotEmpty)
          .toList();
    }
    if (raw is Map) {
      return raw.entries
          .map((e) => ProductSpec(label: '${e.key}', value: '${e.value}'))
          .toList();
    }
    return const <ProductSpec>[];
  }
}

// Helper functions (null safety examples)

String? _firstText(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is String && value.trim().isNotEmpty) return value.trim();
    if (value is num) return value.toString();
  }
  return null;
}

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? 0;
  return 0;
}

double _asDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) {
    // Converts text like "$1,599.00" into a number.
    final cleaned = value.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(cleaned) ?? 0;
  }
  return 0;
}

/// Formats a price with thousands separators: 1599 -> "$1,599", 9.5 -> "$9.50"
String formatPrice(double value) {
  final whole = value.truncate();
  final cents = ((value - whole) * 100).round();
  final digits = whole.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final fromEnd = digits.length - i;
    buffer.write(digits[i]);
    if (fromEnd > 1 && fromEnd % 3 == 1) buffer.write(',');
  }
  if (cents == 0) return '\$$buffer';
  return '\$$buffer.${cents.toString().padLeft(2, '0')}';
}

/// If the data has no category, guess it from the product name.
String _guessCategory(Map<String, dynamic> json) {
  final name =
      (_firstText(json, const ['name', 'title', 'product_name']) ?? '')
          .toLowerCase();
  if (name.contains('airpods') ||
      name.contains('homepod') ||
      name.contains('beats') ||
      name.contains('speaker') ||
      name.contains('headphone')) {
    return 'Audio';
  }
  if (name.contains('iphone') || name.contains('phone')) return 'Phone';
  if (name.contains('macbook') ||
      name.contains('laptop') ||
      name.contains('imac') ||
      name.contains('mac mini')) {
    return 'Computer';
  }
  if (name.contains('ipad') || name.contains('tablet')) return 'Tablet';
  if (name.contains('watch')) return 'Watch';
  if (name.contains('tv')) return 'TV';
  return 'Other';
}