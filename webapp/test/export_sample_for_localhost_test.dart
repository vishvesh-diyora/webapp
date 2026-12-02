import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:webapp/core/domain/category_type.dart';
import 'package:webapp/features/export/static_site_exporter.dart';
import 'package:webapp/features/templates/catalog/template_catalog.dart';

/// One-off helper: `flutter test test/export_sample_for_localhost_test.dart`
/// writes a demo ZIP to ~/Desktop/northline-sample-website.zip
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('export sample business site zip for local serve', () async {
    final def = TemplateCatalog.byTypeAndTemplate(CategoryType.businessProfile, 1)!;
    final doc = def.toDocument();
    final bytes = await StaticSiteExporter.buildZipBytes(doc);
    final home = Platform.environment['HOME'] ?? '';
    final zipPath = '$home/Desktop/northline-sample-website.zip';
    await File(zipPath).writeAsBytes(bytes, flush: true);
    // ignore: avoid_print
    print('Wrote $zipPath (${bytes.length} bytes)');
  });
}