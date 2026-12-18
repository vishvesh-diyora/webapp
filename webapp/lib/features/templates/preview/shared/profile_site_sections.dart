import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webapp/core/domain/category_type.dart';
import 'package:webapp/features/dashboard/widgets/portfolio/portfolio_helpers.dart';
import 'package:webapp/features/templates/preview/layout_theme.dart';
import 'package:webapp/core/runtime/preview_performance.dart';
import 'package:webapp/core/social/social_links_icon_row.dart';
import 'package:webapp/features/templates/preview/shared/catalog_store_footer.dart';
import 'package:webapp/features/templates/preview/shared/profile_section_chrome.dart';
import 'package:webapp/features/templates/preview/shared/site_image.dart';
import 'package:webapp/features/templates/preview/shared/site_section_config.dart';
import 'package:webapp/features/website/domain/entities/website_document.dart';

/// Business & portfolio sections — honors [siteSections] toggles and template chrome.
class ProfileSiteSections extends StatelessWidget {
  const ProfileSiteSections({
    super.key,
    required this.document,
    required this.compact,
    this.theme,
    this.includeFooter = true,
    this.skipBlockKeys = const {},
    this.onlyKeys,
  });

  final WebsiteDocument document;
  final bool compact;
  final LayoutTheme? theme;
  final bool includeFooter;
  final Set<String> skipBlockKeys;
  final Set<String>? onlyKeys;

  bool _allows(String key) => onlyKeys == null || onlyKeys!.contains(key);

  ProfileSectionChrome _chrome() =>
      ProfileSectionChrome.resolve(document, compact);

  LayoutTheme _theme(ProfileSectionChrome chrome) => theme ?? chrome.layoutTheme;

  Map<String, dynamic> get _primary =>
      document.blockByContentType(1)?.contentData ?? const {};

  Map<String, dynamic> get _secondary =>
      document.blockByContentType(2)?.contentData ?? const {};

  Map<String, dynamic> get _tertiary =>
      document.blockByContentType(3)?.contentData ?? const {};

  Map<String, dynamic> get _sections =>
      SiteSectionConfig.mergeWithDefaults(_primary, document.type);

  List<Widget> buildSectionChildren() {
    final chrome = _chrome();
    final layout = _theme(chrome);
    final children = <Widget>[];

    void addSection(String title, Widget body) {
      final section = _sectionShell(chrome, title, body);
      children.add(
        PreviewPerformance.exportHosted ? RepaintBoundary(child: section) : section,
      );
    }

    if (_allows(SiteSectionConfig.about) &&
        SiteSectionConfig.enabled(_sections, SiteSectionConfig.about)) {
      final about = (_secondary['about'] as String? ?? '').trim();
      if (about.isNotEmpty) {
        addSection(
          SiteSectionConfig.title(_sections, SiteSectionConfig.about, 'About'),
          Text(about, style: chrome.bodyStyle()),
        );
      }
    }

    final offerings = _offeringsList();
    if (_allows(SiteSectionConfig.offerings) &&
        SiteSectionConfig.enabled(_sections, SiteSectionConfig.offerings) &&
        offerings.isNotEmpty &&
        !skipBlockKeys.contains('offerings')) {
      addSection(
        SiteSectionConfig.title(
          _sections,
          SiteSectionConfig.offerings,
          document.type == CategoryType.portfolio ? 'Skills' : 'Services',
        ),
        _offeringsBody(chrome, offerings),
      );
    }

    final testimonials = _testimonialsList();
    if (_allows(SiteSectionConfig.testimonials) &&
        SiteSectionConfig.enabled(_sections, SiteSectionConfig.testimonials) &&
        testimonials.isNotEmpty) {
      addSection(
        SiteSectionConfig.title(_sections, SiteSectionConfig.testimonials, 'Testimonials'),
        _testimonialsBody(chrome, testimonials),
      );
    }

    final offers = _list(_secondary, 'offersDiscounts');
    if (_allows(SiteSectionConfig.offers) &&
        SiteSectionConfig.enabled(_sections, SiteSectionConfig.offers) &&
        offers.isNotEmpty) {
      addSection(
        SiteSectionConfig.title(_sections, SiteSectionConfig.offers, 'Offers & Discounts'),
        _offersBody(chrome, offers),
      );
    }

    final branches = _list(_tertiary, 'branches');
    if (_allows(SiteSectionConfig.branches) &&
        SiteSectionConfig.enabled(_sections, SiteSectionConfig.branches) &&
        branches.isNotEmpty) {
      addSection(
        SiteSectionConfig.title(_sections, SiteSectionConfig.branches, 'Our Branches'),
        _branchesBody(chrome, branches),
      );
    }

    final awards = _list(_tertiary, 'awards');
    if (_allows(SiteSectionConfig.awards) &&
        SiteSectionConfig.enabled(_sections, SiteSectionConfig.awards) &&
        awards.isNotEmpty) {
      addSection(
        SiteSectionConfig.title(_sections, SiteSectionConfig.awards, 'Awards & Achievements'),
        _awardsScroller(chrome, awards),
      );
    }

    if (_allows(SiteSectionConfig.contact) && SiteSectionConfig.enabled(_sections, SiteSectionConfig.contact)) {
      addSection(
        SiteSectionConfig.title(_sections, SiteSectionConfig.contact, 'Contact Us'),
        _ContactUsForm(primary: _primary, chrome: chrome, compact: compact),
      );
    }

    if (_allows(SiteSectionConfig.footer) &&
        includeFooter &&
        SiteSectionConfig.enabled(_sections, SiteSectionConfig.footer)) {
      final footer = _primary['footer'];
      if (footer is Map && (footer['body'] as String? ?? '').trim().isNotEmpty) {
        children.add(_customFooter(chrome, Map<String, dynamic>.from(footer)));
        children.add(
          Padding(
            padding: chrome.sectionPadding,
            child: SocialLinksIconRow.fromPrimary(_primary, compact: compact),
          ),
        );
      } else {
        children.add(CatalogStoreFooter(primary: _primary, theme: layout, compact: compact));
      }
    }

    return children;
  }

  /// One [SliverToBoxAdapter] per section — use inside [CustomScrollView] for smooth hosting.
  List<Widget> toSlivers() {
    final children = buildSectionChildren();
    return [for (final child in children) SliverToBoxAdapter(child: child)];
  }

  @override
  Widget build(BuildContext context) {
    final children = buildSectionChildren();
    if (children.isEmpty) return const SizedBox.shrink();

    return ColoredBox(
      color: _chrome().scaffoldBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  Widget _sectionShell(ProfileSectionChrome chrome, String title, Widget body) {
    final inner = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        chrome.sectionHeader(title),
        SizedBox(height: chrome.gapAfterHeader),
        body,
        SizedBox(height: compact ? 20 : 28),
      ],
    );
    final padded = Padding(padding: chrome.sectionPadding, child: inner);
    if (chrome.sectionBandColor != null) {
      return ColoredBox(color: chrome.sectionBandColor!, child: padded);
    }
    return padded;
  }

  List<dynamic> _offeringsList() {
    final src = SiteSectionConfig.offeringsSource(_sections, document.type);
    final block = switch (src.block) {
      1 => _primary,
      3 => _tertiary,
      _ => _secondary,
    };
    final raw = block[src.key];
    if (raw is List) return raw;
    return const [];
  }

  List<Map<String, dynamic>> _testimonialsList() => _list(_secondary, 'testimonials');

  List<Map<String, dynamic>> _list(Map<String, dynamic> block, String key) {
    final raw = block[key];
    if (raw is! List) return const [];
    return [for (final e in raw) if (e is Map) Map<String, dynamic>.from(e)];
  }

  Widget _offeringsBody(ProfileSectionChrome chrome, List<dynamic> items) {
    final strings = items.every((e) => e is String);
    if (strings) {
      return Wrap(
        spacing: compact ? 8 : 10,
        runSpacing: compact ? 8 : 10,
        children: [
          for (final s in items)
            if (s is String && s.isNotEmpty)
              Container(
                padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 14, vertical: compact ? 8 : 10),
                decoration: chrome.chipDecoration(),
                child: Text(s, style: chrome.bodyStyle(size: 12)),
              ),
        ],
      );
    }
    return Column(
      children: [
        for (final item in items)
          if (item is Map)
            Padding(
              padding: EdgeInsets.only(bottom: compact ? 10 : 12),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(compact ? 12 : 14),
                decoration: chrome.cardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['title'] as String? ?? item['name'] as String? ?? '',
                      style: chrome.emphasisStyle(size: compact ? 14 : 16),
                    ),
                    if ((item['description'] as String? ?? item['price']?.toString() ?? '').isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          item['description'] as String? ?? item['price']?.toString() ?? '',
                          style: chrome.bodyStyle(size: 12),
                        ),
                      ),
                  ],
                ),
              ),
            ),
      ],
    );
  }

  Widget _testimonialCard(ProfileSectionChrome chrome, Map<String, dynamic> t, {double? width}) {
    var review = t['review'] as String? ?? t['quote'] as String? ?? '';
    if (chrome.uppercaseTestimonials) review = review.toUpperCase();
    final name = t['name'] as String? ?? t['author'] as String? ?? '';
    final rating = (t['rating'] as num?)?.toDouble() ?? 5;

    final card = Container(
      width: width,
      padding: EdgeInsets.all(compact ? 12 : 14),
      decoration: chrome.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PortfolioDesignHelpers.starRating(rating, color: chrome.starColor, size: compact ? 12 : 14),
          SizedBox(height: compact ? 8 : 10),
          if (width != null)
            Expanded(
              child: Text(
                review,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: chrome.bodyStyle(size: 12),
              ),
            )
          else
            Text(review, style: chrome.bodyStyle()),
          if (name.isNotEmpty) ...[
            SizedBox(height: compact ? 8 : 10),
            Text(name, style: chrome.emphasisStyle(size: 12)),
          ],
        ],
      ),
    );
    return card;
  }

  Widget _testimonialsBody(ProfileSectionChrome chrome, List<Map<String, dynamic>> items) {
    if (chrome.horizontalTestimonials) {
      return SizedBox(
        height: compact ? 120 : 140,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: items.length,
          separatorBuilder: (_, _) => SizedBox(width: compact ? 10 : 12),
          itemBuilder: (_, i) => _testimonialCard(chrome, items[i], width: compact ? 210 : 250),
        ),
      );
    }
    return Column(
      children: [
        for (final t in items)
          Padding(
            padding: EdgeInsets.only(bottom: compact ? 10 : 12),
            child: _testimonialCard(chrome, t),
          ),
      ],
    );
  }

  Widget _offersBody(ProfileSectionChrome chrome, List<Map<String, dynamic>> offers) {
    return Column(
      children: [
        for (final o in offers)
          Padding(
            padding: EdgeInsets.only(bottom: compact ? 8 : 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 10, vertical: compact ? 4 : 6),
                  decoration: chrome.offerBadgeDecoration(o['badge'] as String? ?? 'OFFER'),
                  child: Text(
                    (o['badge'] as String? ?? 'OFFER').toUpperCase(),
                    style: chrome.offerBadgeTextStyle(),
                  ),
                ),
                SizedBox(width: compact ? 10 : 12),
                Expanded(
                  child: Text(
                    o['text'] as String? ?? o['label'] as String? ?? '',
                    style: chrome.bodyStyle(),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _branchesBody(ProfileSectionChrome chrome, List<Map<String, dynamic>> branches) {
    final layout = chrome.layoutTheme;
    return Column(
      children: [
        for (final b in branches)
          Padding(
            padding: EdgeInsets.only(bottom: compact ? 10 : 12),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(compact ? 12 : 14),
              decoration: chrome.cardDecoration(),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.place_outlined, color: layout.primary, size: compact ? 22 : 26),
                  SizedBox(width: compact ? 10 : 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(b['name'] as String? ?? 'Branch', style: chrome.emphasisStyle()),
                        if ((b['address'] as String? ?? '').isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(b['address'] as String? ?? '', style: chrome.bodyStyle(size: 12)),
                          ),
                        if ((b['location'] as String? ?? '').isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(b['location'] as String? ?? '', style: chrome.subtleStyle()),
                          ),
                        if ((b['phone'] as String? ?? '').isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(b['phone'] as String? ?? '', style: chrome.subtleStyle()),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _awardsScroller(ProfileSectionChrome chrome, List<Map<String, dynamic>> awards) {
    final layout = chrome.layoutTheme;
    return SizedBox(
      height: compact ? 130 : 150,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: awards.length,
        separatorBuilder: (_, _) => SizedBox(width: compact ? 10 : 12),
        itemBuilder: (context, i) {
          final a = awards[i];
          final text = (a['text'] as String? ?? a['title'] as String? ?? '').trim();
          final image = a['image'] as String?;
          return Container(
            width: compact ? 200 : 240,
            padding: EdgeInsets.all(compact ? 10 : 12),
            decoration: chrome.cardDecoration(highlighted: true),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (image != null && image.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(layout.radius),
                    child: SiteImage(path: image, width: double.infinity, height: compact ? 48 : 56),
                  ),
                if (image != null && image.isNotEmpty) SizedBox(height: compact ? 8 : 10),
                Expanded(
                  child: Text(
                    text,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: chrome.bodyStyle(size: 12),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _customFooter(ProfileSectionChrome chrome, Map<String, dynamic> footer) {
    final body = footer['body'] as String? ?? '';
    final note = footer['note'] as String? ?? '';
    return Container(
      width: double.infinity,
      padding: chrome.sectionPadding,
      decoration: BoxDecoration(
        color: chrome.layoutTheme.secondary.withValues(alpha: 0.08),
        border: Border(top: BorderSide(color: chrome.layoutTheme.primary.withValues(alpha: 0.2))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (body.isNotEmpty) Text(body, style: chrome.bodyStyle(size: 12)),
          if (note.isNotEmpty) ...[
            SizedBox(height: compact ? 6 : 8),
            Text(note, style: chrome.subtleStyle()),
          ],
        ],
      ),
    );
  }
}

class _ContactUsForm extends StatefulWidget {
  const _ContactUsForm({
    required this.primary,
    required this.chrome,
    required this.compact,
  });

  final Map<String, dynamic> primary;
  final ProfileSectionChrome chrome;
  final bool compact;

  @override
  State<_ContactUsForm> createState() => _ContactUsFormState();
}

class _ContactUsFormState extends State<_ContactUsForm> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _message = TextEditingController();

  Map<String, dynamic> get _form {
    final raw = widget.primary['contactForm'];
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return const {};
  }

  Future<void> _submit() async {
    final wa =
        (widget.primary['whatsapp'] as String? ?? _form['whatsapp'] as String? ?? '').replaceAll(RegExp(r'\D'), '');
    if (wa.isEmpty) return;
    final template = _form['messageTemplate'] as String? ??
        'Hi, I am {{name}}.\nPhone: {{phone}}\nEmail: {{email}}\n\n{{message}}';
    final text = template
        .replaceAll('{{name}}', _name.text.trim())
        .replaceAll('{{phone}}', _phone.text.trim())
        .replaceAll('{{email}}', _email.text.trim())
        .replaceAll('{{message}}', _message.text.trim());
    final uri = Uri.parse('https://wa.me/$wa?text=${Uri.encodeComponent(text)}');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chrome = widget.chrome;
    final c = widget.compact;
    final fieldStyle = chrome.fieldTextStyle();

    return Column(
      children: [
        TextField(
          controller: _name,
          decoration: chrome.inputDecoration(context, 'Your name'),
          style: fieldStyle,
          cursorColor: chrome.layoutTheme.primary,
        ),
        SizedBox(height: c ? 8 : 10),
        TextField(
          controller: _phone,
          decoration: chrome.inputDecoration(context, 'Phone'),
          keyboardType: TextInputType.phone,
          style: fieldStyle,
          cursorColor: chrome.layoutTheme.primary,
        ),
        SizedBox(height: c ? 8 : 10),
        TextField(
          controller: _email,
          decoration: chrome.inputDecoration(context, 'Email'),
          keyboardType: TextInputType.emailAddress,
          style: fieldStyle,
          cursorColor: chrome.layoutTheme.primary,
        ),
        SizedBox(height: c ? 8 : 10),
        TextField(
          controller: _message,
          decoration: chrome.inputDecoration(context, 'Message'),
          maxLines: 3,
          style: fieldStyle,
          cursorColor: chrome.layoutTheme.primary,
        ),
        SizedBox(height: c ? 12 : 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _submit,
            style: chrome.submitButtonStyle(),
            child: Text(
              _form['submitLabel'] as String? ?? 'Send via WhatsApp',
              style: chrome.emphasisStyle(size: 13).copyWith(color: chrome.submitForegroundColor),
            ),
          ),
        ),
      ],
    );
  }
}