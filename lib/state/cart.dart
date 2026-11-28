import 'package:flutter/widgets.dart';

import '../models/product.dart';

/// One line in the cart: which product and how many.
class CartLine {
  CartLine(this.product, {this.quantity = 1});

  final Product product;
  int quantity;

  double get total => product.price * quantity;
}

/// Cart simulation (simple state update with the cart button).
/// ChangeNotifier comes with the Flutter SDK, it is not an extra package.
/// When the cart changes, notifyListeners() is called and every widget
/// listening to the cart (badge, cart page, detail page) rebuilds itself.
class CartModel extends ChangeNotifier {
  // A Map keeps insertion order; adding the same product again increases quantity.
  final Map<int, CartLine> _lines = <int, CartLine>{};

  List<CartLine> get lines => List<CartLine>.unmodifiable(_lines.values);

  bool get isEmpty => _lines.isEmpty;

  /// Total number of items in the cart (the number on the badge).
  int get itemCount =>
      _lines.values.fold<int>(0, (sum, line) => sum + line.quantity);

  double get totalPrice =>
      _lines.values.fold<double>(0, (sum, line) => sum + line.total);

  int quantityOf(Product product) => _lines[product.id]?.quantity ?? 0;

  void add(Product product) {
    final line = _lines[product.id];
    if (line == null) {
      _lines[product.id] = CartLine(product);
    } else {
      line.quantity++;
    }
    notifyListeners();
  }

  /// Decreases the quantity by one; removes the product when it reaches 0.
  void removeOne(Product product) {
    final line = _lines[product.id];
    if (line == null) return;
    if (line.quantity > 1) {
      line.quantity--;
    } else {
      _lines.remove(product.id);
    }
    notifyListeners();
  }

  void removeAll(Product product) {
    if (_lines.remove(product.id) != null) notifyListeners();
  }

  void clear() {
    _lines.clear();
    notifyListeners();
  }
}

/// Places the cart at the top of the widget tree so every page can reach
/// the same cart with CartScope.of(context).
/// InheritedNotifier is also part of the Flutter SDK.
class CartScope extends InheritedNotifier<CartModel> {
  const CartScope({
    super.key,
    required CartModel cart,
    required super.child,
  }) : super(notifier: cart);

  /// Reads the cart AND rebuilds this widget whenever the cart changes.
  static CartModel of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<CartScope>();
    assert(scope != null, 'CartScope was not found in the widget tree.');
    return scope!.notifier!;
  }

  /// Only reads the cart (does not trigger a rebuild).
  /// Use this inside button callbacks.
  static CartModel read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<CartScope>();
    assert(scope != null, 'CartScope was not found in the widget tree.');
    return scope!.notifier!;
  }
}