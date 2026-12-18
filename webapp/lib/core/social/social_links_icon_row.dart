import 'package:flutter/material.dart';
import 'package:webapp/core/social/social_links_resolver.dart';
import 'package:webapp/core/social/social_platform_link_button.dart';

/// Branded social PNG row — shared by catalog, business, and portfolio footers.
class SocialLinksIconRow extends StatelessWidget {
  const SocialLinksIconRow({
    super.key,
    required this.links,
    this.compact = false,
    this.spacing,
    this.iconSize,
  });

  final List<ResolvedSocialLink> links;
  final bool compact;
  final double? spacing;
  final double? iconSize;

  factory SocialLinksIconRow.fromPrimary(
    Map<String, dynamic> primary, {
    bool compact = false,
    double? spacing,
    double? iconSize,
  }) {
    return SocialLinksIconRow(
      links: SocialLinksResolver.fromPrimary(primary),
      compact: compact,
      spacing: spacing,
      iconSize: iconSize,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (links.isEmpty) return const SizedBox.shrink();

    final gap = spacing ?? (compact ? 10.0 : 12.0);
    final size = iconSize ?? (compact ? 40.0 : 44.0);

    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final link in links)
          SocialPlatformLinkButton(
            platformId: link.platformId,
            url: link.url,
            size: size,
          ),
      ],
    );
  }
}