import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../models/product.dart';

/// Shows a product image.
/// Local data uses "assets/images/..." paths, so Image.asset is used.
/// Data from the internet uses web addresses, so Image.network is used.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.product,
    this.fit = BoxFit.cover,
  });

  final Product product;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (product.image.isEmpty) return const _ImagePlaceholder();

    if (product.isNetworkImage) {
      return Image.network(
        product.image,
        fit: fit,
        errorBuilder: (_, __, ___) => const _ImagePlaceholder(),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const ColoredBox(
            color: AppColors.surface,
            child: Center(
              child: SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        },
      );
    }

    return Image.asset(
      product.image,
      fit: fit,
      errorBuilder: (_, __, ___) => const _ImagePlaceholder(),
    );
  }
}

/// Grey box with an icon, shown when the image cannot be loaded.
class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.surface,
      child: Center(
        child: Icon(Icons.image_outlined, color: AppColors.muted, size: 36),
      ),
    );
  }
}