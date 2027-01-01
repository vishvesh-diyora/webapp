/// Normalizes user-entered site URLs for preview and admin routes.
String normalizeSiteUrl(String input) {
  var raw = input.trim();
  if (raw.isEmpty) return raw;
  if (!raw.contains('://')) {
    raw = 'https://$raw';
  }
  final uri = Uri.tryParse(raw);
  if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
    throw FormatException('Enter a valid website address.');
  }
  final path = uri.path == '/' ? '' : uri.path.replaceAll(RegExp(r'/+$'), '');
  return uri.replace(path: path).toString();
}

String siteAdminUrl(String siteUrl) {
  final normalized = normalizeSiteUrl(siteUrl);
  final uri = Uri.parse(normalized);
  var path = uri.path;
  if (path.endsWith('/admin')) {
    return normalized;
  }
  if (path.isEmpty || path == '/') {
    path = '/admin';
  } else {
    path = '${path.replaceAll(RegExp(r'/+$'), '')}/admin';
  }
  return uri.replace(path: path).toString();
}

String defaultDisplayNameForUrl(String url) {
  try {
    final uri = Uri.parse(normalizeSiteUrl(url));
    return uri.host;
  } catch (_) {
    return url;
  }
}

bool isValidSiteUrlInput(String input) {
  try {
    normalizeSiteUrl(input);
    return true;
  } catch (_) {
    return false;
  }
}