import 'package:webapp/core/social/social_platforms.dart';

/// One resolved social link for footer / profile bars.
class ResolvedSocialLink {
  const ResolvedSocialLink({required this.platformId, required this.url});

  final String platformId;
  final String url;
}

/// Resolves [socialLinks] JSON + legacy top-level fields for all template types.
abstract final class SocialLinksResolver {
  static List<ResolvedSocialLink> fromPrimary(Map<String, dynamic> primary) {
    final links = <ResolvedSocialLink>[];
    final seenUrls = <String>{};

    void addResolved(String platformId, String? url, {String? platformLabel}) {
      final trimmed = url?.trim() ?? '';
      if (trimmed.isEmpty || seenUrls.contains(trimmed)) return;
      seenUrls.add(trimmed);
      final resolved = SocialPlatforms.resolvePlatformId(
        platformId: platformId,
        platformLabel: platformLabel,
        url: trimmed,
      );
      links.add(ResolvedSocialLink(platformId: resolved, url: trimmed));
    }

    final raw = primary['socialLinks'];
    if (raw is List) {
      for (final item in raw) {
        if (item is! Map) continue;
        addResolved(
          item['icon'] as String? ?? '',
          item['url'] as String? ?? '',
          platformLabel: item['platform'] as String?,
        );
      }
    }

    addResolved(SocialPlatforms.instagram.id, primary['instagram'] as String?);
    addResolved(SocialPlatforms.facebook.id, primary['facebook'] as String?);
    addResolved(SocialPlatforms.whatsapp.id, _whatsappUrl(primary['whatsapp'] as String?));
    addResolved(SocialPlatforms.twitter.id, primary['twitter'] as String?);
    addResolved(SocialPlatforms.linkedin.id, primary['linkedin'] as String?);

    return links;
  }

  static String? _whatsappUrl(String? phone) {
    if (phone == null || phone.trim().isEmpty) return null;
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return null;
    return 'https://wa.me/$digits';
  }
}