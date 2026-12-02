import 'package:flutter/material.dart';
import 'package:webapp/core/domain/category_type.dart';
import 'package:webapp/features/templates/preview/layout_theme.dart';
import 'package:webapp/features/templates/preview/shared/catalog_listing_skins.dart';
import 'package:webapp/features/website/domain/entities/website_document.dart';

/// Template-matched section chrome for business + portfolio profile blocks.
class ProfileSectionChrome {
  ProfileSectionChrome._({
    required this.layoutTheme,
    required this.compact,
    required this.sectionPadding,
    required this.scaffoldBackground,
    this.sectionBandColor,
    required this.horizontalTestimonials,
    required Widget Function(String title) header,
    required BoxDecoration Function({bool highlighted}) card,
    required BoxDecoration Function() chip,
    required TextStyle Function({double size}) body,
    required TextStyle Function({double size}) emphasis,
    required TextStyle Function({double size}) subtle,
    required Color star,
    required BoxDecoration Function(String badge) offerBadge,
    required Color inputBorder,
    required Color submitBg,
    required Color submitFg,
    required Color badgeFg,
    required this.fieldFill,
    required this.fieldLabel,
    required this.fieldText,
    required this.fieldHint,
    this.uppercaseTestimonials = false,
  })  : _header = header,
        _card = card,
        _chip = chip,
        _body = body,
        _emphasis = emphasis,
        _subtle = subtle,
        _star = star,
        _offerBadge = offerBadge,
        _inputBorder = inputBorder,
        _submitBg = submitBg,
        _submitFg = submitFg,
        _badgeFg = badgeFg;

  final LayoutTheme layoutTheme;
  final bool compact;
  final EdgeInsets sectionPadding;
  final Color scaffoldBackground;
  final Color? sectionBandColor;
  final bool horizontalTestimonials;
  final bool uppercaseTestimonials;

  final Widget Function(String title) _header;
  final BoxDecoration Function({bool highlighted}) _card;
  final BoxDecoration Function() _chip;
  final TextStyle Function({double size}) _body;
  final TextStyle Function({double size}) _emphasis;
  final TextStyle Function({double size}) _subtle;
  final Color _star;
  final BoxDecoration Function(String badge) _offerBadge;
  final Color _inputBorder;
  final Color _submitBg;
  final Color _submitFg;
  final Color _badgeFg;

  final Color fieldFill;
  final Color fieldLabel;
  final Color fieldText;
  final Color fieldHint;

  Color get submitForegroundColor => _submitFg;

  static ProfileSectionChrome resolve(WebsiteDocument document, bool compact) {
    final primary = document.blockByContentType(1)?.contentData;
    final layout = LayoutTheme.fromContent(primary);
    if (document.type == CategoryType.portfolio && document.templateType <= 11) {
      return _portfolioHandcrafted(document.templateType, compact, layout);
    }
    return _themeLinked(layout, compact);
  }

  static ProfileSectionChrome _themeLinked(LayoutTheme theme, bool compact) {
    return ProfileSectionChrome._(
      layoutTheme: theme,
      compact: compact,
      sectionPadding: theme.pad(compact),
      scaffoldBackground: theme.background,
      sectionBandColor: null,
      horizontalTestimonials: false,
      header: (title) => CatalogListingSkins.sectionHeader(title, theme, compact),
      card: ({bool highlighted = false}) => theme.cardDecoration(),
      chip: () => theme.cardDecoration().copyWith(
        border: Border.all(color: theme.primary.withValues(alpha: 0.35)),
      ),
      body: ({double size = 13}) => theme.body(compact, size: size),
      emphasis: ({double size = 14}) =>
          theme.heading(compact, size: size).copyWith(fontWeight: FontWeight.w600),
      subtle: ({double size = 11}) =>
          theme.body(compact, size: size).copyWith(color: theme.text.withValues(alpha: 0.55)),
      star: theme.accent,
      offerBadge: (badge) => BoxDecoration(
        color: theme.primary,
        borderRadius: BorderRadius.circular(theme.radius),
      ),
      inputBorder: theme.text.withValues(alpha: 0.2),
      submitBg: theme.primary,
      submitFg: Colors.white,
      badgeFg: Colors.white,
      fieldFill: theme.surface,
      fieldLabel: theme.text.withValues(alpha: 0.9),
      fieldText: theme.text,
      fieldHint: theme.text.withValues(alpha: 0.45),
    );
  }

  static ProfileSectionChrome _portfolioHandcrafted(int templateType, bool compact, LayoutTheme layout) {
    final t = templateType.clamp(1, 11);
    return switch (t) {
      1 => _monoChrome(compact, layout),
      2 => _darkDevChrome(compact, layout),
      3 => _swissChrome(compact, layout),
      4 => _noirChrome(compact, layout),
      5 => _editorialChrome(compact, layout),
      6 => _auroraChrome(compact, layout),
      7 => _neonChrome(compact, layout),
      8 => _pastelChrome(compact, layout),
      9 => _brutalChrome(compact, layout),
      10 => _natureChrome(compact, layout),
      11 => _luxuryChrome(compact, layout),
      _ => _themeLinked(layout, compact),
    };
  }

  static ProfileSectionChrome _monoChrome(bool c, LayoutTheme layout) {
    const band = Color(0xFF1F1F1F);
    const surface = Color(0xFF2A2A2A);
  return ProfileSectionChrome._(
      layoutTheme: layout.copyWithOverrides(
        background: surface,
        surface: band,
        text: Colors.white,
        primary: Colors.white,
        accent: Colors.white70,
      ),
      compact: c,
      sectionPadding: EdgeInsets.all(c ? 16 : 24),
      scaffoldBackground: surface,
      sectionBandColor: band,
      horizontalTestimonials: false,
      header: (title) => Text(
        title.toUpperCase(),
        style: TextStyle(
          color: Colors.white54,
          letterSpacing: 2,
          fontSize: c ? 9 : 10,
        ),
      ),
      card: ({bool highlighted = false}) => const BoxDecoration(
        border: Border(left: BorderSide(color: Color(0x66FFFFFF), width: 2)),
      ),
      chip: () => BoxDecoration(
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(4),
      ),
      body: ({double size = 13}) => TextStyle(
        color: Colors.white.withValues(alpha: 0.8),
        fontSize: c ? size * 0.85 : size,
        height: 1.45,
        fontStyle: FontStyle.italic,
      ),
      emphasis: ({double size = 14}) => TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
        fontSize: c ? size * 0.85 : size,
      ),
      subtle: ({double size = 11}) => TextStyle(color: Colors.white54, fontSize: c ? size * 0.9 : size),
      star: Colors.white,
      offerBadge: (_) => BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(2)),
      inputBorder: Colors.white24,
      submitBg: Colors.white,
      submitFg: surface,
      badgeFg: surface,
      fieldFill: const Color(0xFF2A2A2A),
      fieldLabel: Colors.white70,
      fieldText: Colors.white,
      fieldHint: Colors.white38,
    );
  }

  static ProfileSectionChrome _darkDevChrome(bool c, LayoutTheme layout) {
    const accent = Color(0xFF8B5CF6);
    const band = Color(0xFF0A0A0A);
    const card = Color(0xFF141414);
    return ProfileSectionChrome._(
      layoutTheme: layout.copyWithOverrides(
        background: Colors.black,
        surface: card,
        text: Colors.white,
        primary: accent,
        accent: accent,
      ),
      compact: c,
      sectionPadding: EdgeInsets.all(c ? 16 : 20),
      scaffoldBackground: Colors.black,
      sectionBandColor: band,
      horizontalTestimonials: true,
      header: (title) => Text(
        title.toUpperCase(),
        style: TextStyle(
          color: accent,
          fontWeight: FontWeight.w700,
          fontSize: c ? 11 : 12,
          letterSpacing: 1.5,
        ),
      ),
      card: ({bool highlighted = false}) => BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      chip: () => BoxDecoration(
        border: Border.all(color: accent.withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(20),
      ),
      body: ({double size = 13}) => TextStyle(color: Colors.white70, fontSize: c ? size * 0.85 : size, height: 1.4),
      emphasis: ({double size = 14}) => TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
        fontSize: c ? size * 0.85 : size,
      ),
      subtle: ({double size = 11}) => TextStyle(color: Colors.white54, fontSize: c ? size * 0.9 : size),
      star: accent,
      offerBadge: (_) => BoxDecoration(color: accent, borderRadius: BorderRadius.circular(12)),
      inputBorder: accent.withValues(alpha: 0.4),
      submitBg: accent,
      submitFg: Colors.white,
      badgeFg: Colors.white,
      fieldFill: const Color(0xFF1A1A1A),
      fieldLabel: Colors.white70,
      fieldText: Colors.white,
      fieldHint: Colors.white38,
    );
  }

  static ProfileSectionChrome _swissChrome(bool c, LayoutTheme layout) {
    return ProfileSectionChrome._(
      layoutTheme: layout.copyWithOverrides(
        background: Colors.white,
        surface: Colors.white,
        text: const Color(0xFF0F172A),
        primary: const Color(0xFF0F172A),
        accent: const Color(0xFF64748B),
      ),
      compact: c,
      sectionPadding: EdgeInsets.symmetric(vertical: c ? 20 : 28, horizontal: c ? 18 : 28),
      scaffoldBackground: Colors.white,
      sectionBandColor: null,
      horizontalTestimonials: false,
      header: (title) => Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: c ? 10 : 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.8,
          color: const Color(0xFF334155),
        ),
      ),
      card: ({bool highlighted = false}) => const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      chip: () => const BoxDecoration(),
      body: ({double size = 13}) => TextStyle(
        fontSize: c ? size * 0.85 : size,
        fontStyle: FontStyle.italic,
        height: 1.5,
        color: const Color(0xFF334155),
      ),
      emphasis: ({double size = 14}) => TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: c ? size * 0.85 : size,
        color: const Color(0xFF0F172A),
      ),
      subtle: ({double size = 11}) => const TextStyle(color: Color(0xFF64748B)),
      star: const Color(0xFF0F172A),
      offerBadge: (_) => BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(2),
      ),
      inputBorder: const Color(0xFFE2E8F0),
      submitBg: const Color(0xFF0F172A),
      submitFg: Colors.white,
      badgeFg: Colors.white,
      fieldFill: Colors.white,
      fieldLabel: const Color(0xFF334155),
      fieldText: const Color(0xFF0F172A),
      fieldHint: const Color(0xFF94A3B8),
    );
  }

  static ProfileSectionChrome _noirChrome(bool c, LayoutTheme layout) {
    const gold = Color(0xFFD4AF37);
    const bg = Color(0xFF0C0C0C);
    return ProfileSectionChrome._(
      layoutTheme: layout.copyWithOverrides(
        background: bg,
        surface: const Color(0xFF1A1A1A),
        text: Colors.white,
        primary: gold,
        accent: gold,
      ),
      compact: c,
      sectionPadding: EdgeInsets.all(c ? 18 : 24),
      scaffoldBackground: bg,
      sectionBandColor: const Color(0xFF141414),
      horizontalTestimonials: false,
      header: (title) => Text(
        title.toUpperCase(),
        style: TextStyle(
          color: gold,
          fontSize: c ? 12 : 14,
          letterSpacing: 3,
          fontWeight: FontWeight.w300,
        ),
      ),
      card: ({bool highlighted = false}) => BoxDecoration(
        border: Border.all(color: gold.withValues(alpha: 0.35)),
        color: const Color(0xFF1A1A1A),
      ),
      chip: () => BoxDecoration(border: Border.all(color: gold.withValues(alpha: 0.5))),
      body: ({double size = 13}) => TextStyle(color: Colors.white70, fontSize: c ? size * 0.9 : size, height: 1.5),
      emphasis: ({double size = 14}) => TextStyle(color: gold, fontWeight: FontWeight.w600, fontSize: c ? size * 0.9 : size),
      subtle: ({double size = 11}) => TextStyle(color: Colors.white54, fontSize: c ? size * 0.9 : size),
      star: gold,
      offerBadge: (_) => BoxDecoration(border: Border.all(color: gold), color: Colors.transparent),
      inputBorder: gold.withValues(alpha: 0.35),
      submitBg: gold,
      submitFg: Colors.black,
      badgeFg: gold,
      fieldFill: const Color(0xFF1A1A1A),
      fieldLabel: Colors.white70,
      fieldText: Colors.white,
      fieldHint: Colors.white38,
    );
  }

  static ProfileSectionChrome _editorialChrome(bool c, LayoutTheme layout) {
    const red = Color(0xFFDC2626);
    return ProfileSectionChrome._(
      layoutTheme: layout.copyWithOverrides(
        background: const Color(0xFFFFFBF5),
        surface: Colors.white,
        text: Colors.black,
        primary: red,
        accent: const Color(0xFFFBBF24),
      ),
      compact: c,
      sectionPadding: EdgeInsets.all(c ? 16 : 22),
      scaffoldBackground: const Color(0xFFFFFBF5),
      sectionBandColor: Colors.white,
      horizontalTestimonials: false,
      header: (title) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: c ? 26 : 32,
              fontWeight: FontWeight.w800,
              color: red,
              height: 0.95,
            ),
          ),
          const Spacer(),
          Container(width: c ? 40 : 56, height: 4, color: const Color(0xFFFBBF24)),
        ],
      ),
      card: ({bool highlighted = false}) => BoxDecoration(
        color: Colors.white,
        border: Border(left: BorderSide(color: red, width: 4)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      chip: () => BoxDecoration(color: red.withValues(alpha: 0.08)),
      body: ({double size = 13}) => TextStyle(fontSize: c ? size * 0.9 : size, height: 1.55, color: Colors.black87),
      emphasis: ({double size = 14}) => TextStyle(fontWeight: FontWeight.w800, fontSize: c ? size * 0.9 : size),
      subtle: ({double size = 11}) => const TextStyle(color: Color(0xFF6B7280)),
      star: const Color(0xFFFBBF24),
      offerBadge: (_) => const BoxDecoration(color: Color(0xFFDC2626)),
      inputBorder: Colors.black12,
      submitBg: red,
      submitFg: Colors.white,
      badgeFg: Colors.white,
      fieldFill: Colors.white,
      fieldLabel: const Color(0xFF374151),
      fieldText: Colors.black87,
      fieldHint: const Color(0xFF9CA3AF),
    );
  }

  static ProfileSectionChrome _auroraChrome(bool c, LayoutTheme layout) {
    return _themeLinked(
      layout.copyWithOverrides(
        cardStyle: 'glass',
        background: const Color(0xFFF5F3FF),
      ),
      c,
    );
  }

  static ProfileSectionChrome _neonChrome(bool c, LayoutTheme layout) {
    const cyan = Color(0xFF00F5FF);
    const bg = Color(0xFF050510);
    return ProfileSectionChrome._(
      layoutTheme: layout.copyWithOverrides(
        background: bg,
        surface: const Color(0xFF111827),
        text: cyan,
        primary: cyan,
        accent: const Color(0xFFFF006E),
      ),
      compact: c,
      sectionPadding: EdgeInsets.all(c ? 14 : 18),
      scaffoldBackground: bg,
      sectionBandColor: const Color(0xFF0A0A14),
      horizontalTestimonials: true,
      header: (title) => Text(
        '> ${title.toUpperCase()}',
        style: TextStyle(
          color: cyan,
          fontFamily: 'monospace',
          fontSize: c ? 10 : 11,
        ),
      ),
      card: ({bool highlighted = false}) => BoxDecoration(
        color: const Color(0xFF111827),
        border: Border.all(color: cyan.withValues(alpha: 0.45)),
        boxShadow: [BoxShadow(color: cyan.withValues(alpha: 0.15), blurRadius: 12)],
      ),
      chip: () => BoxDecoration(
        border: Border.all(color: const Color(0xFFFF006E).withValues(alpha: 0.6)),
      ),
      body: ({double size = 13}) => TextStyle(
        color: Colors.white70,
        fontFamily: 'monospace',
        fontSize: c ? size * 0.85 : size,
      ),
      emphasis: ({double size = 14}) => TextStyle(color: cyan, fontFamily: 'monospace', fontWeight: FontWeight.w600),
      subtle: ({double size = 11}) => TextStyle(color: Colors.white54, fontFamily: 'monospace', fontSize: c ? size * 0.9 : size),
      star: const Color(0xFFFF006E),
      offerBadge: (_) => BoxDecoration(
        color: cyan.withValues(alpha: 0.15),
        border: Border.all(color: cyan),
      ),
      inputBorder: cyan.withValues(alpha: 0.4),
      submitBg: cyan,
      submitFg: Colors.black,
      badgeFg: cyan,
      fieldFill: const Color(0xFF0D1117),
      fieldLabel: cyan.withValues(alpha: 0.9),
      fieldText: Colors.white,
      fieldHint: Colors.white38,
    );
  }

  static ProfileSectionChrome _pastelChrome(bool c, LayoutTheme layout) {
    return _themeLinked(
      layout.copyWithOverrides(
        background: const Color(0xFFFFF5F7),
        primary: const Color(0xFFEC4899),
        accent: const Color(0xFFF472B6),
        cardStyle: 'soft',
        radius: 24,
      ),
      c,
    );
  }

  static ProfileSectionChrome _brutalChrome(bool c, LayoutTheme layout) {
    return ProfileSectionChrome._(
      layoutTheme: layout.copyWithOverrides(
        background: const Color(0xFFF5F5F0),
        text: Colors.black,
        primary: Colors.black,
        accent: const Color(0xFFFFE500),
      ),
      compact: c,
      sectionPadding: EdgeInsets.symmetric(horizontal: c ? 16 : 24, vertical: c ? 12 : 16),
      scaffoldBackground: const Color(0xFFF5F5F0),
      sectionBandColor: null,
      horizontalTestimonials: false,
      uppercaseTestimonials: true,
      header: (title) => Container(
        width: double.infinity,
        color: Colors.black,
        padding: EdgeInsets.all(c ? 8 : 10),
        child: Text(
          title.toUpperCase(),
          style: TextStyle(
            color: const Color(0xFFFFE500),
            fontWeight: FontWeight.w900,
            fontSize: c ? 12 : 14,
          ),
        ),
      ),
      card: ({bool highlighted = false}) => const BoxDecoration(color: Colors.black),
      chip: () => const BoxDecoration(color: Color(0xFFFFE500)),
      body: ({double size = 13}) => TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w700,
        fontSize: c ? size * 0.75 : size * 0.85,
        height: 1.4,
      ),
      emphasis: ({double size = 14}) => TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w900,
        fontSize: c ? size * 0.75 : size * 0.85,
      ),
      subtle: ({double size = 11}) => const TextStyle(color: Colors.white70),
      star: const Color(0xFFFFE500),
      offerBadge: (_) => const BoxDecoration(color: Color(0xFFFFE500)),
      inputBorder: Colors.black,
      submitBg: Colors.black,
      submitFg: const Color(0xFFFFE500),
      badgeFg: Colors.black,
      fieldFill: Colors.white,
      fieldLabel: Colors.black87,
      fieldText: Colors.black,
      fieldHint: Colors.black54,
    );
  }

  static ProfileSectionChrome _natureChrome(bool c, LayoutTheme layout) {
    const sage = Color(0xFF4A7C59);
    const cream = Color(0xFFF7F3EB);
    return ProfileSectionChrome._(
      layoutTheme: layout.copyWithOverrides(
        background: cream,
        surface: Colors.white,
        text: const Color(0xFF1C3829),
        primary: sage,
        accent: const Color(0xFF86EFAC),
        cardStyle: 'organic',
        footerStyle: 'nature',
      ),
      compact: c,
      sectionPadding: EdgeInsets.all(c ? 18 : 24),
      scaffoldBackground: cream,
      sectionBandColor: Colors.white,
      horizontalTestimonials: false,
      header: (title) => Row(
        children: [
          Icon(Icons.spa_outlined, color: sage, size: c ? 18 : 20),
          SizedBox(width: c ? 8 : 10),
          Text(title, style: TextStyle(color: sage, fontWeight: FontWeight.w600, fontSize: c ? 16 : 18)),
        ],
      ),
      card: ({bool highlighted = false}) => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: sage.withValues(alpha: 0.25)),
      ),
      chip: () => BoxDecoration(
        color: sage.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: sage.withValues(alpha: 0.35)),
      ),
      body: ({double size = 13}) => TextStyle(color: const Color(0xFF1C3829).withValues(alpha: 0.85), fontSize: c ? size * 0.9 : size, height: 1.5),
      emphasis: ({double size = 14}) => TextStyle(color: sage, fontWeight: FontWeight.w700, fontSize: c ? size * 0.9 : size),
      subtle: ({double size = 11}) => TextStyle(color: sage.withValues(alpha: 0.7), fontSize: c ? size * 0.9 : size),
      star: sage,
      offerBadge: (_) => BoxDecoration(color: sage, borderRadius: BorderRadius.circular(20)),
      inputBorder: sage.withValues(alpha: 0.35),
      submitBg: sage,
      submitFg: Colors.white,
      badgeFg: Colors.white,
      fieldFill: Colors.white,
      fieldLabel: sage,
      fieldText: const Color(0xFF1C3829),
      fieldHint: const Color(0xFF4A7C59),
    );
  }

  static ProfileSectionChrome _luxuryChrome(bool c, LayoutTheme layout) {
    const gold = Color(0xFFD4AF37);
    const marble = Color(0xFFFAF8F5);
    return ProfileSectionChrome._(
      layoutTheme: layout.copyWithOverrides(
        background: marble,
        surface: Colors.white,
        text: const Color(0xFF1C1917),
        primary: gold,
        accent: marble,
        cardStyle: 'gold',
        footerStyle: 'premium',
      ),
      compact: c,
      sectionPadding: EdgeInsets.all(c ? 20 : 28),
      scaffoldBackground: marble,
      sectionBandColor: Colors.white,
      horizontalTestimonials: false,
      header: (title) => Column(
        children: [
          Text(
            title.toUpperCase(),
            style: TextStyle(
              color: gold,
              letterSpacing: 4,
              fontSize: c ? 11 : 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: c ? 6 : 8),
          Container(width: 48, height: 1, color: gold.withValues(alpha: 0.6)),
        ],
      ),
      card: ({bool highlighted = false}) => BoxDecoration(
        color: Colors.white,
        border: Border.all(color: gold.withValues(alpha: 0.45)),
      ),
      chip: () => BoxDecoration(border: Border.all(color: gold.withValues(alpha: 0.55))),
      body: ({double size = 13}) => TextStyle(color: const Color(0xFF1C1917).withValues(alpha: 0.75), fontSize: c ? size * 0.95 : size, height: 1.6),
      emphasis: ({double size = 14}) => TextStyle(color: const Color(0xFF1C1917), fontWeight: FontWeight.w600, fontSize: c ? size * 0.95 : size),
      subtle: ({double size = 11}) => TextStyle(color: gold, fontSize: c ? size * 0.95 : size),
      star: gold,
      offerBadge: (_) => BoxDecoration(border: Border.all(color: gold), color: gold.withValues(alpha: 0.08)),
      inputBorder: gold.withValues(alpha: 0.4),
      submitBg: const Color(0xFF1C1917),
      submitFg: gold,
      badgeFg: gold,
      fieldFill: Colors.white,
      fieldLabel: const Color(0xFF1C1917).withValues(alpha: 0.75),
      fieldText: const Color(0xFF1C1917),
      fieldHint: const Color(0xFF78716C),
    );
  }

  Widget sectionHeader(String title) => _header(title);

  BoxDecoration cardDecoration({bool highlighted = false}) => _card(highlighted: highlighted);

  BoxDecoration chipDecoration() => _chip();

  TextStyle bodyStyle({double size = 13}) => _body(size: size);

  TextStyle emphasisStyle({double size = 14}) => _emphasis(size: size);

  TextStyle subtleStyle({double size = 11}) => _subtle(size: size);

  Color get starColor => _star;

  BoxDecoration offerBadgeDecoration(String badge) => _offerBadge(badge);

  TextStyle offerBadgeTextStyle() => TextStyle(
        color: _badgeFg,
        fontWeight: FontWeight.w700,
        fontSize: compact ? 9 : 10,
        letterSpacing: 0.5,
      );

  TextStyle fieldTextStyle({double size = 13}) => TextStyle(
        color: fieldText,
        fontSize: compact ? size * 0.92 : size,
        height: 1.4,
      );

  InputDecoration inputDecoration(BuildContext context, String label) {
    final radius = BorderRadius.circular(layoutTheme.radius);
    return InputDecoration(
      labelText: label,
      floatingLabelBehavior: FloatingLabelBehavior.auto,
      isDense: true,
      filled: true,
      fillColor: fieldFill,
      labelStyle: TextStyle(color: fieldLabel, fontSize: compact ? 12 : 13),
      hintStyle: TextStyle(color: fieldHint),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: _inputBorder, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: layoutTheme.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: layoutTheme.primary),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: layoutTheme.primary, width: 1.5),
      ),
    );
  }

  ButtonStyle submitButtonStyle() => FilledButton.styleFrom(
        backgroundColor: _submitBg,
        foregroundColor: _submitFg,
        padding: EdgeInsets.symmetric(vertical: compact ? 12 : 14),
      );

  double get gapAfterHeader => compact ? 10 : 14;
}

extension on LayoutTheme {
  LayoutTheme copyWithOverrides({
    Color? primary,
    Color? secondary,
    Color? accent,
    Color? background,
    Color? surface,
    Color? text,
    String? cardStyle,
    String? footerStyle,
    double? radius,
  }) {
    return LayoutTheme(
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      accent: accent ?? this.accent,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      text: text ?? this.text,
      layout: layout,
      radius: radius ?? this.radius,
      fontScale: fontScale,
      spacing: spacing,
      heroStyle: heroStyle,
      cardStyle: cardStyle ?? this.cardStyle,
      navStyle: navStyle,
      footerStyle: footerStyle ?? this.footerStyle,
      animation: animation,
      variant: variant,
      secondaryLayout: secondaryLayout,
      tertiaryLayout: tertiaryLayout,
    );
  }
}