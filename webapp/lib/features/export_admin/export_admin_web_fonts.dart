/// Injected into export [index.html] so Plus Jakarta Sans loads for /admin on web.
abstract final class ExportAdminWebFonts {
  static const htmlHeadLinks = '''
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:ital,wght@0,400;0,500;0,600;0,700;0,800;1,400&display=swap" rel="stylesheet">
''';
}