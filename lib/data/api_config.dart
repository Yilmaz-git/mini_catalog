/// Data sources.
/// These addresses do not represent a real e-commerce backend; they are used
/// to teach API usage, data modeling and listing logic.
class ApiConfig {
  ApiConfig._();

  /// Product data
  static const String productsUrl = 'https://wantapi.com/products.php';

  /// Banner image
  static const String bannerUrl = 'https://wantapi.com/assets/banner.png';

  /// Optional alternative test APIs. To try one, put it in [productsUrl];
  /// the model also understands keys like "title" and "thumbnail".
  static const String fakeStoreUrl = 'https://fakestoreapi.com/products';
  static const String dummyJsonUrl = 'https://dummyjson.com/products';

  /// true: try the internet first, fall back to the local JSON if it fails.
  /// false: always use the local JSON simulation (no internet needed).
  static const bool useRemoteProducts = true;

  static const Duration timeout = Duration(seconds: 6);

  /// JSON simulation: a copy of the API response stored inside the app.
  static const String localProductsAsset = 'assets/data/products.json';

  /// Local image used when the banner cannot be loaded from the internet.
  static const String localBannerAsset = 'assets/images/banner.png';
}