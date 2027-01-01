import 'package:flutter/rendering.dart';

/// Tuning for hosted export sites (Cloudflare, static ZIP) vs in-app builder preview.
abstract final class PreviewPerformance {
  /// Set via `--dart-define=EXPORT_VIEWER=true` when building [export_viewer_main].
  static const bool exportHosted = bool.fromEnvironment('EXPORT_VIEWER', defaultValue: false);

  /// Hosted sites keep the same motion as the in-app preview.
  static bool get reduceMotion => false;

  /// Extra layout cache ahead of the viewport (logical pixels).
  static double get scrollCacheExtent => exportHosted ? 640 : 480;

  static ScrollCacheExtent get scrollCache => ScrollCacheExtent.pixels(scrollCacheExtent);

  /// Muted reel autoplay on app preview and hosted web.
  static bool get autoplayCatalogReels => true;

  /// Horizontal reel strip is lazy; keep the full catalog like the app.
  static int maxCatalogReelsOnScreen(int visibleSlots) => 1000;

  /// Banner carousel auto-advance matches the in-app preview.
  static bool get autoplayCatalogBanners => true;

  /// Ecommerce / restaurant reels stay visible on hosted sites.
  static bool get showCatalogReels => true;

  /// Keep the paging banner carousel on hosted sites.
  static bool get staticCatalogBanners => false;

  /// Keep template card shadows / glass so hosted sites match the app.
  static bool get lightweightCards => false;

  /// Keep custom catalog skins (2–11). Product cells are lazy slivers instead.
  static bool get efficientCatalogProductGrid => false;

  /// Keep UI motion on hosted sites.
  static bool get disableUiAnimations => false;

  /// Hosted galleries match the in-app preview.
  static int get maxHostedGalleryItems => 10000;

  /// Gift reveal particles stay on for hosted sites.
  static bool get giftParticleEffects => true;
}
