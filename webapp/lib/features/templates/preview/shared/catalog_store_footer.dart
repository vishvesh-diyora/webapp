import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webapp/core/social/social_links_icon_row.dart';
import 'package:webapp/core/social/social_links_resolver.dart';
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
    final social = SocialLinksResolver.fromPrimary(primary);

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
          SocialLinksIconRow(links: social, compact: compact),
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

}
