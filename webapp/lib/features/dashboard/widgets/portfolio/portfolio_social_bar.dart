import 'package:flutter/material.dart';
import 'package:webapp/core/social/social_platform_link_button.dart';
import 'package:webapp/core/social/social_platforms.dart';
import 'package:webapp/features/dashboard/models/portfolio_content.dart';

enum SocialBarVariant {
  outlined,
  filled,
  glass,
  minimal,
  neon,
  brutalist,
  luxury,
  pastel,
}

class PortfolioSocialBar extends StatelessWidget {
  const PortfolioSocialBar({
    super.key,
    required this.links,
    required this.compact,
    required this.variant,
    this.centered = false,
    this.iconColor,
    this.borderColor,
  });

  final List<PortfolioSocialLink> links;
  final bool compact;
  final SocialBarVariant variant;
  final bool centered;
  final Color? iconColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 36.0 : 42.0;
    return Wrap(
      spacing: compact ? 10 : 12,
      runSpacing: compact ? 10 : 12,
      alignment: centered ? WrapAlignment.center : WrapAlignment.start,
      children: [
        for (final link in links)
          SocialPlatformLinkButton(
            platformId: SocialPlatforms.resolvePlatformId(
              platformId: link.platformId.isNotEmpty ? link.platformId : null,
              platformLabel: link.platform,
              url: link.url,
            ),
            url: link.url,
            size: size,
          ),
      ],
    );
  }
}

/// Responsive hero name block used across designs.
class PortfolioNameBlock extends StatelessWidget {
  const PortfolioNameBlock({
    super.key,
    required this.name,
    required this.accentColor,
    required this.nameColor,
    required this.nameSize,
    this.align = TextAlign.start,
  });

  final String name;
  final Color accentColor;
  final Color nameColor;
  final double nameSize;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: align,
      text: TextSpan(
        style: TextStyle(
          fontSize: nameSize,
          fontWeight: FontWeight.w800,
          height: 1.1,
          letterSpacing: -0.5,
        ),
        children: [
          TextSpan(text: "I'm ", style: TextStyle(color: accentColor)),
          TextSpan(text: name, style: TextStyle(color: nameColor)),
        ],
      ),
    );
  }
}