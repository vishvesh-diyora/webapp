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
    final asset = SocialPlatforms.assetFor(platformId);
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
              ? Image.asset(asset, width: size, height: size, fit: BoxFit.contain)
              : Icon(Icons.link_rounded, size: size * 0.5, color: const Color(0xFF64748B)),
        ),
      ),
    );
  }
}