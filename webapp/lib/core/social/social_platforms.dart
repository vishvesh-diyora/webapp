import 'package:url_launcher/url_launcher.dart';

/// Supported social platforms for admin + all website templates.
class SocialPlatformOption {
  const SocialPlatformOption({
    required this.id,
    required this.label,
    required this.assetPath,
  });

  final String id;
  final String label;
  final String assetPath;
}

abstract final class SocialPlatforms {
  static const instagram = SocialPlatformOption(
    id: 'instagram',
    label: 'Instagram',
    assetPath: 'assets/social/instagram.png',
  );
  static const tiktok = SocialPlatformOption(
    id: 'tiktok',
    label: 'TikTok',
    assetPath: 'assets/social/tiktok.png',
  );
  static const facebook = SocialPlatformOption(
    id: 'facebook',
    label: 'Facebook',
    assetPath: 'assets/social/facebook.png',
  );
  static const whatsapp = SocialPlatformOption(
    id: 'whatsapp',
    label: 'WhatsApp',
    assetPath: 'assets/social/whatsapp.png',
  );
  static const linkedin = SocialPlatformOption(
    id: 'linkedin',
    label: 'LinkedIn',
    assetPath: 'assets/social/linkedin.png',
  );
  static const youtube = SocialPlatformOption(
    id: 'youtube',
    label: 'YouTube',
    assetPath: 'assets/social/youtube.png',
  );
  static const twitter = SocialPlatformOption(
    id: 'twitter',
    label: 'Twitter (X)',
    assetPath: 'assets/social/twitter.png',
  );
  static const telegram = SocialPlatformOption(
    id: 'telegram',
    label: 'Telegram',
    assetPath: 'assets/social/telegram.png',
  );

  static const List<SocialPlatformOption> all = [
    instagram,
    tiktok,
    facebook,
    whatsapp,
    linkedin,
    youtube,
    twitter,
    telegram,
  ];

  static SocialPlatformOption? byId(String? id) {
    if (id == null || id.trim().isEmpty) return null;
    final key = normalizeId(id);
    for (final p in all) {
      if (p.id == key) return p;
    }
    return null;
  }

  /// Best canonical id using stored fields and the link URL.
  static String resolvePlatformId({
    String? platformId,
    String? platformLabel,
    String? url,
  }) {
    for (final candidate in [platformId, platformLabel]) {
      final option = byId(candidate);
      if (option != null) return option.id;
    }
    final fromUrl = platformIdFromUrl(url);
    if (fromUrl != null) return fromUrl;

    final fallback = normalizeId(platformId ?? platformLabel);
    if (byId(fallback) != null) return fallback;
    return instagram.id;
  }

  static String? platformIdFromUrl(String? url) {
    final trimmed = url?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null) return null;
    final hostPath = '${uri.host}${uri.path}'.toLowerCase();
    if (hostPath.contains('instagram')) return instagram.id;
    if (hostPath.contains('tiktok')) return tiktok.id;
    if (hostPath.contains('facebook') || hostPath.contains('fb.com')) return facebook.id;
    if (hostPath.contains('whatsapp') || hostPath.contains('wa.me')) return whatsapp.id;
    if (hostPath.contains('linkedin')) return linkedin.id;
    if (hostPath.contains('youtube') || hostPath.contains('youtu.be')) return youtube.id;
    if (hostPath.contains('twitter') || hostPath.contains('x.com')) return twitter.id;
    if (hostPath.contains('telegram') || hostPath.contains('t.me')) return telegram.id;
    return null;
  }

  static String? assetFor(String? id, {String? url}) =>
      byId(resolvePlatformId(platformId: id, url: url))?.assetPath;

  static String labelFor(String? id) => byId(id)?.label ?? 'Link';

  /// Maps stored JSON (`icon` / `platform`) to a canonical platform id.
  static String normalizeId(String? raw) {
    final text = (raw ?? '').trim().toLowerCase();
    if (text.contains('insta')) return instagram.id;
    if (text.contains('tiktok') || text == 'tik') return tiktok.id;
    if (text.contains('facebook') || text == 'fb') return facebook.id;
    if (text.contains('whatsapp') || text == 'wa') return whatsapp.id;
    if (text.contains('linkedin')) return linkedin.id;
    if (text.contains('youtube') || text == 'yt') return youtube.id;
    if (text.contains('twitter') || text == 'x') return twitter.id;
    if (text.contains('telegram') || text == 'tg') return telegram.id;
    for (final p in all) {
      if (text == p.id || text == p.label.toLowerCase()) return p.id;
    }
    return text.isEmpty ? instagram.id : text;
  }

  static Map<String, dynamic> jsonEntry(SocialPlatformOption platform, {String url = ''}) => {
        'platform': platform.label,
        'url': url,
        'icon': platform.id,
      };

  static void applyPlatformToMap(Map<String, dynamic> item, String platformId) {
    final platform = byId(platformId) ?? instagram;
    item['icon'] = platform.id;
    item['platform'] = platform.label;
  }

  static Future<void> openUrl(String url) async {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return;
    final uri = Uri.tryParse(trimmed);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}