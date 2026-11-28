import 'package:flutter/material.dart';

import '../data/api_config.dart';

/// Promotion banner on the home page.
/// The image is loaded from the internet (wantapi.com). Until it loads,
/// or if there is no internet, the local banner inside the app is shown,
/// so the banner area is never empty.
class PromoBanner extends StatelessWidget {
  const PromoBanner({super.key, this.height = 92});

  final double height;

  @override
  Widget build(BuildContext context) {
    final fallback = Image.asset(ApiConfig.localBannerAsset, fit: BoxFit.cover);

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Image.network(
          ApiConfig.bannerUrl,
          fit: BoxFit.cover,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (wasSynchronouslyLoaded || frame != null) return child;
            return fallback; // not loaded yet
          },
          errorBuilder: (_, __, ___) => fallback, // no internet / error
        ),
      ),
    );
  }
}