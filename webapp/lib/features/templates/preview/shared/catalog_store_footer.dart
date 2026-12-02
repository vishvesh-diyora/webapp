import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webapp/core/social/social_platform_link_button.dart';
import 'package:webapp/core/social/social_platforms.dart';
import 'package:webapp/features/templates/preview/layout_theme.dart';

/// Contact + social footer for ecommerce, restaurant, and business profile previews.
class CatalogStoreFooter extends StatelessWidget {
  const CatalogStoreFooter({
    super.key,
    required this.primary,
    required this.theme,
    required this.compact,
  });

  final Map<String, dynamic> primary;
  final LayoutTheme theme;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final email = primary['email'] as String? ?? '';
    final address = primary['address'] as String? ?? '';
    final phone = _displayPhone(primary);
    final social = _resolveSocialLinks(primary);

    if (email.isEmpty && address.isEmpty && phone.isEmpty && social.isEmpty) {
      return const SizedBox.shrink();
    }

    final styleName = theme.footerStyle;
    final Color? foreground = switch (styleName) {
      'brutal' => theme.text,
      'premium' => theme.primary,
      'dark' || 'gradient' || 'grid' || 'mono' => Colors.white,
      _ => null,
    };
    final iconColor = switch (styleName) {
      'brutal' => theme.text,
      'premium' => theme.primary,
      'dark' || 'gradient' || 'grid' || 'mono' => Colors.white,
      _ => theme.primary,
    };
    final padding = switch (theme.footerStyle) {
      'compact' => EdgeInsets.symmetric(
          horizontal: compact ? 12 : 16,
          vertical: compact ? 10 : 12,
        ),
      'wide' => EdgeInsets.fromLTRB(
          compact ? 20 : 28,
          compact ? 20 : 26,
          compact ? 20 : 28,
          compact ? 22 : 30,
        ),
      _ => theme.pad(compact),
    };
    final decoration = switch (theme.footerStyle) {
      'gradient' => BoxDecoration(
          gradient: LinearGradient(
            colors: [theme.secondary, theme.primary],
          ),
        ),
      'dark' || 'brutal' => BoxDecoration(color: theme.secondary),
      'columns' => BoxDecoration(
          color: theme.surface,
          border: Border(top: BorderSide(color: theme.primary, width: 3)),
        ),
      'wide' => BoxDecoration(
          color: theme.surface,
          border: Border(top: BorderSide(color: theme.primary.withValues(alpha: 0.35))),
        ),
      'nature' => BoxDecoration(
          color: theme.background,
          border: Border(top: BorderSide(color: theme.accent, width: 4)),
        ),
      'premium' => BoxDecoration(
          color: theme.secondary,
          border: Border(top: BorderSide(color: theme.primary, width: 1)),
        ),
      'grid' => BoxDecoration(
          color: theme.secondary,
          border: Border(top: BorderSide(color: theme.primary, width: 2)),
        ),
      'mono' => BoxDecoration(
          color: theme.secondary,
          border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.35))),
        ),
      _ => null,
    };

    return Container(
      width: double.infinity,
      padding: padding,
      color: decoration == null ? theme.surface : null,
      decoration: decoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (phone.isNotEmpty) ...[
            _phoneRow(phone, foreground: foreground, iconColor: iconColor),
            SizedBox(height: compact ? 8 : 10),
          ],
          if (email.isNotEmpty) ...[
            _row(Icons.mail_outline_rounded, email, foreground: foreground, iconColor: iconColor),
            SizedBox(height: compact ? 8 : 10),
          ],
          if (address.isNotEmpty) ...[
            _row(Icons.location_on_outlined, address, foreground: foreground, iconColor: iconColor),
            SizedBox(height: compact ? 12 : 14),
          ],
          if (social.isNotEmpty)
            Wrap(
              spacing: compact ? 10 : 12,
              runSpacing: compact ? 10 : 12,
              children: [
                for (final link in social)
                  SocialPlatformLinkButton(
                    platformId: link.platformId,
                    url: link.url,
                    size: compact ? 40 : 44,
                  ),
              ],
            ),
        ],
      ),
    );
  }

  static String _displayPhone(Map<String, dynamic> primary) {
    final phone = (primary['phone'] as String? ?? '').trim();
    if (phone.isNotEmpty) return phone;
    return (primary['whatsapp'] as String? ?? '').trim();
  }

  Widget _row(IconData icon, String text, {Color? foreground, required Color iconColor}) {
    final style = foreground == null
        ? theme.body(compact, size: 12)
        : theme.body(compact, size: 12).copyWith(color: foreground);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: compact ? 18 : 20, color: iconColor),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }

  Widget _phoneRow(String phone, {Color? foreground, required Color iconColor}) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    final canCall = digits.isNotEmpty;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: canCall
            ? () {
                final uri = Uri.parse('tel:$digits');
                launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            : null,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.phone_outlined, size: compact ? 18 : 20, color: iconColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  phone,
                  style: foreground == null
                      ? theme.body(compact, size: 12)
                      : theme.body(compact, size: 12).copyWith(color: foreground),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static List<_SocialLink> _resolveSocialLinks(Map<String, dynamic> primary) {
    final links = <_SocialLink>[];
    final seen = <String>{};

    void add(String platformId, String? url) {
      final trimmed = url?.trim() ?? '';
      if (trimmed.isEmpty || seen.contains(trimmed)) return;
      seen.add(trimmed);
      links.add(_SocialLink(platformId: platformId, url: trimmed));
    }

    final raw = primary['socialLinks'];
    if (raw is List) {
      for (final item in raw) {
        if (item is! Map) continue;
        final url = item['url'] as String? ?? '';
        final key = SocialPlatforms.normalizeId(item['icon'] as String? ?? item['platform'] as String?);
        add(key, url);
      }
    }

    add(SocialPlatforms.instagram.id, primary['instagram'] as String?);
    add(SocialPlatforms.facebook.id, primary['facebook'] as String?);
    add('whatsapp', _whatsappUrl(primary['whatsapp'] as String?));
    add(SocialPlatforms.twitter.id, primary['twitter'] as String?);
    add(SocialPlatforms.linkedin.id, primary['linkedin'] as String?);

    return links;
  }

  static String? _whatsappUrl(String? phone) {
    if (phone == null || phone.trim().isEmpty) return null;
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return null;
    return 'https://wa.me/$digits';
  }

}

class _SocialLink {
  const _SocialLink({required this.platformId, required this.url});
  final String platformId;
  final String url;
}
