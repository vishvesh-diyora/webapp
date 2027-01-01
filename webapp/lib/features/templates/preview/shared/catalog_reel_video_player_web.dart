import 'dart:async';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;
import 'package:webapp/features/templates/preview/shared/catalog_product_utils.dart';

/// Shared blob URLs so reel rebuilds do not re-download the same MP4.
final Map<String, Future<String?>> _reelBlobUrlCache = {};

Future<String?> _cachedReelBlobUrl(String normalizedUrl) async {
  final pending = _reelBlobUrlCache.putIfAbsent(normalizedUrl, () => _fetchReelBlobUrl(normalizedUrl));
  final url = await pending;
  if (url == null) {
    _reelBlobUrlCache.remove(normalizedUrl);
  }
  return url;
}

Future<String?> _fetchReelBlobUrl(String normalizedUrl) async {
  for (final candidate in catalogReelVideoFetchCandidates(normalizedUrl)) {
    try {
      final response = await web.window.fetch(candidate.toJS).toDart;
      if (!response.ok) continue;
      final blob = await response.blob().toDart;
      if (blob.size <= 0) continue;
      return web.URL.createObjectURL(blob);
    } catch (_) {
      // Try the next candidate (Drive CORS / network).
    }
  }
  return null;
}

/// Reel playback on Flutter web.
///
/// Drive MP4s send `Cross-Origin-Resource-Policy: same-site`, so a raw
/// `<video src>` is blocked. Fetching the bytes (CORS `*`) and playing a blob
/// URL restores muted autoplay without a Drive iframe.
class CatalogReelVideoPlayer extends StatefulWidget {
  const CatalogReelVideoPlayer({
    super.key,
    required this.url,
    required this.placeholder,
    required this.error,
  });

  final String url;
  final Widget placeholder;
  final Widget error;

  @override
  State<CatalogReelVideoPlayer> createState() => _CatalogReelVideoPlayerState();
}

class _CatalogReelVideoPlayerState extends State<CatalogReelVideoPlayer> {
  late String _viewType;
  String? _objectUrl;
  web.HTMLVideoElement? _video;
  web.IntersectionObserver? _observer;
  bool _ready = false;
  bool _failed = false;
  bool _viewRegistered = false;

  @override
  void initState() {
    super.initState();
    _viewType = 'catalog-reel-${identityHashCode(this)}';
    _prepare();
  }

  @override
  void didUpdateWidget(covariant CatalogReelVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _teardownPlayback();
      _ready = false;
      _failed = false;
      _objectUrl = null;
      _viewRegistered = false;
      _viewType = 'catalog-reel-${identityHashCode(this)}-${widget.url.hashCode}';
      _prepare();
    }
  }

  Future<void> _prepare() async {
    final normalized = catalogNormalizeReelVideoUrl(widget.url);
    String? blobUrl;
    try {
      blobUrl = await _cachedReelBlobUrl(normalized).timeout(const Duration(seconds: 8));
    } on TimeoutException {
      blobUrl = null;
    }
    if (!mounted) return;
    if (blobUrl == null) {
      final fileId = catalogDriveFileIdFromUrl(widget.url) ?? catalogDriveFileIdFromUrl(normalized);
      if (fileId != null) {
        // Last resort: Drive embed. Autoplay is less reliable than blob video.
        _objectUrl = null;
        _registerIframeFallback(normalized);
      } else {
        _objectUrl = normalized;
        _registerView();
      }
      setState(() {});
      return;
    }
    _objectUrl = blobUrl;
    _registerView();
    setState(() {});
  }

  void _registerIframeFallback(String normalizedUrl) {
    if (_viewRegistered) return;
    _viewRegistered = true;
    final fileId = catalogDriveFileIdFromUrl(widget.url) ?? catalogDriveFileIdFromUrl(normalizedUrl);
    final embedUrl = fileId != null ? catalogDrivePreviewEmbedUrl(fileId) : normalizedUrl;
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      if (fileId != null) {
        final iframe = web.HTMLIFrameElement();
        iframe.src = embedUrl;
        iframe.style.border = 'none';
        iframe.style.width = '100%';
        iframe.style.height = '100%';
        iframe.style.pointerEvents = 'none';
        iframe.allow = 'autoplay; fullscreen; encrypted-media';
        iframe.onLoad.listen((_) {
          if (mounted) setState(() => _ready = true);
        });
        iframe.onError.listen((_) {
          if (mounted) setState(() => _failed = true);
        });
        return iframe;
      }
      return _createVideo();
    });
  }

  void _registerView() {
    if (_viewRegistered || _objectUrl == null) return;
    _viewRegistered = true;
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      return _createVideo();
    });
  }

  web.HTMLVideoElement _createVideo() {
    final video = web.HTMLVideoElement();
    video.style.width = '100%';
    video.style.height = '100%';
    video.style.objectFit = 'cover';
    video.style.pointerEvents = 'none';
    video.style.backgroundColor = '#0F172A';
    video.autoplay = true;
    video.muted = true;
    video.defaultMuted = true;
    video.loop = true;
    video.playsInline = true;
    video.controls = false;
    video.preload = 'auto';
    video.setAttribute('muted', '');
    video.setAttribute('playsinline', '');
    video.setAttribute('webkit-playsinline', '');
    video.setAttribute('autoplay', '');
    video.src = _objectUrl ?? '';

    void markReady() {
      if (!mounted || _ready) return;
      setState(() => _ready = true);
    }

    video.onLoadedData.listen((_) {
      markReady();
      video.play();
    });
    video.onCanPlay.listen((_) {
      markReady();
      video.play();
    });
    video.onError.listen((_) {
      if (mounted) setState(() => _failed = true);
    });

    _video = video;
    _observer?.disconnect();
    _observer = web.IntersectionObserver(
      ((JSArray<web.IntersectionObserverEntry> entries, web.IntersectionObserver _) {
        for (final entry in entries.toDart) {
          if (entry.isIntersecting && entry.intersectionRatio >= 0.35) {
            video.play();
          } else {
            video.pause();
          }
        }
      }).toJS,
      web.IntersectionObserverInit(threshold: 0.35.toJS),
    );
    _observer!.observe(video);
    video.play();
    return video;
  }

  void _teardownPlayback() {
    _observer?.disconnect();
    _observer = null;
    _video?.pause();
    _video = null;
  }

  @override
  void dispose() {
    _teardownPlayback();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) return widget.error;
    // Iframe fallback keeps [_objectUrl] null after the view factory is registered.
    if (!_viewRegistered) return widget.placeholder;
    return Stack(
      fit: StackFit.expand,
      children: [
        HtmlElementView(viewType: _viewType),
        if (!_ready) widget.placeholder,
      ],
    );
  }
}
