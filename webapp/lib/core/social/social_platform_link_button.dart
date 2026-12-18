import 'package:flutter/material.dart';
import 'package:webapp/core/social/social_platforms.dart';

/// Tappable branded social icon used across catalog footers and portfolio bars.
class SocialPlatformLinkButton extends StatelessWidget {
  const SocialPlatformLinkButton({
    super.key,
    required this.platformId,
    required this.url,
    this.size = 40,
  });

  final String platformId;
  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final resolvedId = SocialPlatforms.resolvePlatformId(platformId: platformId, url: url);
    final asset = SocialPlatforms.byId(resolvedId)?.assetPath;
    final canOpen = url.trim().isNotEmpty;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: canOpen ? () => SocialPlatforms.openUrl(url) : null,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: asset != null
              ? Image.asset(
                  asset,
                  width: size,
                  height: size,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (_, _, _) => _fallbackIcon(resolvedId),
                )
              : _fallbackIcon(resolvedId),
        ),
      ),
    );
  }

  static Widget _fallbackIcon(String platformId) {
    // Should only happen for unsupported networks; never Material “fake” brand icons.
    return Icon(Icons.link_rounded, size: 20, color: const Color(0xFF64748B));
  }
}