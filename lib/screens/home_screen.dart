import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../data/product_repository.dart';
import '../models/product.dart';
import '../widgets/cart_icon_button.dart';
import '../widgets/product_card.dart';
import '../widgets/promo_banner.dart';

/// Home page + product list ("Discover").
/// StatefulWidget: when the search text or the selected category changes,
/// setState rebuilds the screen (simple search and filtering).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.repository});

  final ProductRepository repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const String _allCategories = 'All';

  final TextEditingController _searchController = TextEditingController();
  late Future<ProductLoadResult> _productsFuture;
  String _query = '';
  String _selectedCategory = _allCategories;

  @override
  void initState() {
    super.initState();
    _productsFuture = widget.repository.loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final future = widget.repository.loadProducts();
    setState(() => _productsFuture = future);
    await future;
  }

  /// Search + category filter.
  List<Product> _filter(List<Product> products) {
    final q = _query.trim().toLowerCase();
    return products.where((p) {
      final categoryOk =
          _selectedCategory == _allCategories || p.category == _selectedCategory;
      final searchOk = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.tagline.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q);
      return categoryOk && searchOk;
    }).toList();
  }

  /// Opens the detail page: Named Route + Route Arguments.
  /// When the detail page closes, it returns how many items were added
  /// (passing data back with Navigator.pop).
  Future<void> _openDetail(Product product) async {
    // Pages in the `routes` table are MaterialPageRoute<dynamic>, so we don't
    // write pushNamed<int>; the result is checked with a type test instead.
    final Object? result = await Navigator.pushNamed(
      context,
      AppRoutes.productDetail,
      arguments: product,
    );
    final int added = result is int ? result : 0;
    if (!mounted || added == 0) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${product.name} added to cart (x$added).')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<ProductLoadResult>(
          future: _productsFuture,
          builder: (context, snapshot) {
            // While reloading, the old data stays on screen.
            if (!snapshot.hasData) {
              if (snapshot.hasError) {
                return _ErrorView(
                  message: 'Could not load products.\n${snapshot.error}',
                  onRetry: _reload,
                );
              }
              return const Center(child: CircularProgressIndicator());
            }

            final result = snapshot.data!;
            final categories = <String>{
              _allCategories,
              ...result.products.map((p) => p.category),
            }.toList();
            final visible = _filter(result.products);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(source: result.source),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      hintText: 'Search products',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear',
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                            ),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: PromoBanner(),
                ),
                SizedBox(
                  height: 48,
                  // Horizontal category list: ListView.builder
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Text(category),
                          selected: category == _selectedCategory,
                          showCheckmark: false,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = category),
                        ),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _reload,
                    child: visible.isEmpty
                        ? const _NoResults()
                        : GridView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                            physics: const AlwaysScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 0.68,
                            ),
                            itemCount: visible.length,
                            itemBuilder: (context, index) {
                              final product = visible[index];
                              return ProductCard(
                                product: product,
                                onTap: () => _openDetail(product),
                              );
                            },
                          ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.source});

  final ProductSource source;

  @override
  Widget build(BuildContext context) {
    final sourceText = source == ProductSource.remote
        ? 'Data: wantapi.com'
        : 'Data: local JSON (simulation)';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Discover',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Find the perfect device for you.',
                  style: TextStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 2),
                Text(
                  sourceText,
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const CartIconButton(),
        ],
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults();

  @override
  Widget build(BuildContext context) {
    // Inside a scrollable list so pull-to-refresh still works.
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: const [
        SizedBox(height: 60),
        Icon(Icons.search_off, size: 48, color: AppColors.muted),
        SizedBox(height: 8),
        Text(
          'No products match your search.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 48, color: AppColors.muted),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}