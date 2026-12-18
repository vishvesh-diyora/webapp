import 'package:flutter/rendering.dart';

/// Tuning for hosted export sites (Cloudflare, static ZIP) vs in-app builder preview.
abstract final class PreviewPerformance {
  /// Set via `--dart-define=EXPORT_VIEWER=true` when building [export_viewer_main].
  static const bool exportHosted = bool.fromEnvironment('EXPORT_VIEWER', defaultValue: false);

  /// Lighter scroll + media on production-hosted templates.
  static bool get reduceMotion => exportHosted;

  /// Extra layout cache ahead of the viewport (logical pixels).
  static double get scrollCacheExtent => exportHosted ? 720 : 480;

  static ScrollCacheExtent get scrollCache => ScrollCacheExtent.pixels(scrollCacheExtent);

  /// Autoplay reel `<video>` / Drive iframes fight CanvasKit scroll on web.
  static bool get autoplayCatalogReels => !exportHosted;

  /// Cap horizontal reel strip length on hosted sites.
  static int maxCatalogReelsOnScreen(int visibleSlots) =>
      exportHosted ? (visibleSlots + 1).clamp(2, 6) : 1000;

  /// Banner carousel auto-advance competes with catalog scroll.
  static bool get autoplayCatalogBanners => !exportHosted;

  /// Reel strip (even static posters) adds decode + layout cost while scrolling.
  static bool get showCatalogReels => !exportHosted;

  /// One banner image instead of [PageView] + timers on static hosts.
  static bool get staticCatalogBanners => exportHosted;

  /// Drop heavy card shadows / glass on product tiles (big CanvasKit win).
  static bool get lightweightCards => exportHosted;

  /// Templates 2–11 custom shrink-wrapped grids → standard lazy grid on host.
  static bool get efficientCatalogProductGrid => exportHosted;

  /// Site-wide: no implicit / hero animations on Cloudflare deploys.
  static bool get disableUiAnimations => exportHosted;

  /// Cap shrink-wrapped portfolio / gallery grids on static hosts.
  static int get maxHostedGalleryItems => exportHosted ? 12 : 10000;

  /// Gift reveal: skip particle overlays that repaint every frame.
  static bool get giftParticleEffects => !exportHosted;
}