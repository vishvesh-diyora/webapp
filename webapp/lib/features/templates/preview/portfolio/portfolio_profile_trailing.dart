import 'package:flutter/material.dart';
import 'package:webapp/features/templates/preview/shared/profile_site_sections.dart';
import 'package:webapp/features/templates/preview/shared/site_section_config.dart';
import 'package:webapp/features/website/domain/entities/website_document.dart';

/// Extra profile sections after hero / reviews / projects in portfolio layouts.
Widget portfolioProfileTrailing(WebsiteDocument document, bool compact) {
  return ProfileSiteSections(
    document: document,
    compact: compact,
    onlyKeys: {
      SiteSectionConfig.about,
      SiteSectionConfig.offerings,
      SiteSectionConfig.offers,
      SiteSectionConfig.branches,
      SiteSectionConfig.awards,
      SiteSectionConfig.contact,
      SiteSectionConfig.footer,
    },
  );
}