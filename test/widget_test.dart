import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mini_catalog/data/product_repository.dart';
import 'package:mini_catalog/main.dart';
import 'package:mini_catalog/models/product.dart';
import 'package:mini_catalog/state/cart.dart';

const _sampleProduct = Product(
  id: 1,
  name: 'Test Product',
  tagline: 'Sample tagline',
  description: 'Sample description',
  price: 1599,
  image: 'assets/images/homepod_mini.png',
  category: 'Audio',
  specs: [ProductSpec(label: 'Size', value: '3.3 in')],
);

/// Fake data source that does not use the internet or files.
class FakeRepository extends ProductRepository {
  @override
  Future<ProductLoadResult> loadProducts() async {
    return const ProductLoadResult(
        <Product>[_sampleProduct], ProductSource.local);
  }
}

void main() {
  group('Product (fromJson / toJson)', () {
    test('converts a JSON object into a model', () {
      final p = Product.fromJson(<String, dynamic>{
        'id': 4,
        'name': 'HomePod mini',
        'tagline': 'Colorful.',
        'price': 99,
        'category': 'Audio',
        'image': 'assets/images/homepod_mini.png',
        'specs': [
          {'label': 'Size', 'value': '3.3 in'},
        ],
      });
      expect(p.id, 4);
      expect(p.name, 'HomePod mini');
      expect(p.price, 99);
      expect(p.specs.single.value, '3.3 in');
      expect(p.isNetworkImage, isFalse);
    });

    test('understands other key names and text prices', () {
      final p = Product.fromJson(<String, dynamic>{
        'id': '7',
        'title': 'Laptop',
        'price': '\$1,599.00',
        'thumbnail': 'https://example.com/a.png',
      });
      expect(p.id, 7);
      expect(p.name, 'Laptop');
      expect(p.price, 1599);
      expect(p.isNetworkImage, isTrue);
      expect(p.specs, isEmpty);
    });

    test('toJson -> fromJson gives the same product', () {
      final copy = Product.fromJson(_sampleProduct.toJson());
      expect(copy, _sampleProduct);
      expect(copy.name, _sampleProduct.name);
      expect(copy.specs.length, 1);
    });

    test('price formatting', () {
      expect(formatPrice(99), '\$99');
      expect(formatPrice(1599), '\$1,599');
      expect(formatPrice(1234567), '\$1,234,567');
      expect(formatPrice(9.5), '\$9.50');
    });
  });

  group('ProductRepository.parseProducts', () {
    test('{"products": [...]} format', () {
      final list = ProductRepository.parseProducts(
        '{"products":[{"id":1,"name":"A","price":10},{"id":2,"name":"","price":5}]}',
      );
      expect(list.length, 1); // product with an empty name is skipped
      expect(list.first.name, 'A');
    });

    test('[...] format', () {
      final list =
          ProductRepository.parseProducts('[{"id":1,"title":"B","price":3}]');
      expect(list.single.name, 'B');
    });
  });

  group('CartModel', () {
    test('add, remove and total', () {
      final cart = CartModel();
      cart.add(_sampleProduct);
      cart.add(_sampleProduct);
      expect(cart.itemCount, 2);
      expect(cart.totalPrice, 3198);

      cart.removeOne(_sampleProduct);
      expect(cart.quantityOf(_sampleProduct), 1);

      cart.removeOne(_sampleProduct);
      expect(cart.isEmpty, isTrue);
    });
  });

  testWidgets('List -> detail -> add to cart -> cart flow', (tester) async {
    // Phone-sized screen
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MiniCatalogApp(repository: FakeRepository()));
    await tester.pump(); // let the Future complete
    await tester.pump();

    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('Test Product'), findsOneWidget);
    expect(find.byType(GridView), findsOneWidget);

    // Search: non-matching text -> product disappears
    await tester.enterText(find.byType(TextField), 'nothing');
    await tester.pump();
    expect(find.text('Test Product'), findsNothing);
    await tester.enterText(find.byType(TextField), 'test');
    await tester.pump();
    expect(find.text('Test Product'), findsOneWidget);

    // Go to the detail page (Route Arguments)
    await tester.tap(find.text('Test Product'));
    await tester.pumpAndSettle();
    expect(find.text('Description'), findsOneWidget);
    expect(find.text('Not in cart'), findsOneWidget);

    // Add to cart -> state updates
    await tester.tap(find.text('Add to Cart'));
    await tester.pump();
    expect(find.text('In cart: 1'), findsOneWidget);

    // Cart page
    await tester.tap(find.byTooltip('Cart'));
    await tester.pumpAndSettle();
    expect(find.text('Checkout'), findsOneWidget);
    expect(find.text('Total (1 items)'), findsOneWidget);

    // Decrease -> cart becomes empty
    await tester.tap(find.byTooltip('Decrease'));
    await tester.pump();
    expect(find.text('Your cart is empty'), findsOneWidget);

    // Let pending SnackBar timers finish
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}