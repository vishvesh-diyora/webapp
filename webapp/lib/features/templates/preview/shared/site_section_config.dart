import 'package:webapp/core/domain/category_type.dart';

/// Section visibility + titles for business profile & portfolio sites.
abstract final class SiteSectionConfig {
  static const offerings = 'offerings';
  static const testimonials = 'testimonials';
  static const offers = 'offers';
  static const branches = 'branches';
  static const awards = 'awards';
  static const contact = 'contact';
  static const footer = 'footer';
  static const about = 'about';
  static const banners = 'banners';

  static Map<String, dynamic> defaults(int categoryType) {
    final isPortfolio = categoryType == CategoryType.portfolio;
    final isBusiness = categoryType == CategoryType.businessProfile;
    return {
      offerings: {
        'enabled': true,
        'title': isPortfolio ? 'Skills & Expertise' : 'Our Services',
        'listBlock': 2,
        'listKey': isPortfolio ? 'skills' : 'services',
      },
      testimonials: {'enabled': true, 'title': 'Testimonials'},
      offers: {'enabled': true, 'title': 'Offers & Discounts'},
      branches: {
        'enabled': !isPortfolio,
        'title': 'Our Branches',
      },
      awards: {'enabled': true, 'title': 'Awards & Achievements'},
      contact: {'enabled': true, 'title': 'Contact Us'},
      footer: {'enabled': true, 'title': 'Footer'},
      about: {'enabled': true, 'title': 'About'},
      if (isBusiness) banners: {'enabled': true, 'title': 'Highlights'},
    };
  }

  static Map<String, dynamic> read(Map<String, dynamic> primary) {
    final raw = primary['siteSections'];
    if (raw is! Map) return {};
    return Map<String, dynamic>.from(raw);
  }

  static Map<String, dynamic> mergeWithDefaults(
    Map<String, dynamic> primary,
    int categoryType,
  ) {
    final base = defaults(categoryType);
    final stored = read(primary);
    for (final entry in base.entries) {
      final key = entry.key;
      final def = Map<String, dynamic>.from(entry.value);
      final fromStore = stored[key];
      if (fromStore is Map) {
        def.addAll(Map<String, dynamic>.from(fromStore));
      }
      base[key] = def;
    }
    return base;
  }

  static bool enabled(Map<String, dynamic> sections, String key) {
    final row = sections[key];
    if (row is! Map) return true;
    return row['enabled'] as bool? ?? true;
  }

  static String title(Map<String, dynamic> sections, String key, String fallback) {
    final row = sections[key];
    if (row is! Map) return fallback;
    final t = row['title'] as String?;
    if (t != null && t.trim().isNotEmpty) return t.trim();
    return fallback;
  }

  static ({int block, String key}) offeringsSource(
    Map<String, dynamic> sections,
    int categoryType,
  ) {
    final row = sections[offerings];
    if (row is Map) {
      final block = row['listBlock'] as int?;
      final listKey = row['listKey'] as String?;
      if (block != null && listKey != null && listKey.isNotEmpty) {
        return (block: block, key: listKey);
      }
    }
    if (categoryType == CategoryType.portfolio) {
      return (block: 2, key: 'skills');
    }
    return (block: 2, key: 'services');
  }
}