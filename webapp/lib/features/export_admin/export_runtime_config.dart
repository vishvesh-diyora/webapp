import 'dart:convert';

/// Runtime settings for the exported static site.
/// Secrets (admin password, GitHub token) come from **Firebase Remote Config**, not hosted files.
class ExportRuntimeConfig {
  const ExportRuntimeConfig({
    required this.siteDataUrl,
    required this.adminUsername,
    required this.adminPassword,
    this.github,
    this.secretsFromFirebase = false,
  });

  final String siteDataUrl;
  final String adminUsername;
  final String adminPassword;
  final ExportGithubConfig? github;
  final bool secretsFromFirebase;

  factory ExportRuntimeConfig.fromJson(Map<String, dynamic> json) {
    final githubRaw = json['github'];
    return ExportRuntimeConfig(
      siteDataUrl: json['siteDataUrl'] as String? ?? 'site.json',
      adminUsername: json['adminUsername'] as String? ?? '',
      adminPassword: json['adminPassword'] as String? ?? '',
      github: githubRaw is Map<String, dynamic>
          ? ExportGithubConfig.fromJson(githubRaw)
          : null,
      secretsFromFirebase: false,
    );
  }

  /// Shipped in the ZIP — no passwords or tokens.
  Map<String, dynamic> toDeployJson() => {
        'siteDataUrl': siteDataUrl,
      };

  Map<String, dynamic> toJson() => {
        'siteDataUrl': siteDataUrl,
        'adminUsername': adminUsername,
        'adminPassword': adminPassword,
        if (github != null) 'github': github!.toJson(),
      };

  static ExportRuntimeConfig deployDefaults = const ExportRuntimeConfig(
    siteDataUrl: 'site.json',
    adminUsername: '',
    adminPassword: '',
    github: null,
  );

  static ExportRuntimeConfig parse(String body) =>
      ExportRuntimeConfig.fromJson(jsonDecode(body) as Map<String, dynamic>);
}

/// Parses Remote Config values (trims, strips pasted GitHub URLs).
String normalizeGithubOwner(String raw) {
  var s = raw.trim();
  final fromUrl = RegExp(r'github\.com/([^/]+)/([^/]+)', caseSensitive: false).firstMatch(s);
  if (fromUrl != null) return fromUrl.group(1)!;
  if (s.contains('/')) return s.split('/').first;
  return s.replaceAll(RegExp(r'^@'), '');
}

String normalizeGithubRepo(String raw) {
  var s = raw.trim();
  final fromUrl = RegExp(r'github\.com/[^/]+/([^/?#]+)', caseSensitive: false).firstMatch(s);
  if (fromUrl != null) s = fromUrl.group(1)!;
  else if (s.contains('/')) s = s.split('/').last;
  return s.replaceAll(RegExp(r'\.git$'), '');
}

class ExportGithubConfig {
  const ExportGithubConfig({
    required this.owner,
    required this.repo,
    required this.branch,
    required this.siteJsonPath,
    required this.mediaFolder,
    required this.token,
  });

  final String owner;
  final String repo;
  final String branch;
  final String siteJsonPath;
  final String mediaFolder;
  final String token;

  bool get isConfigured =>
      owner.isNotEmpty &&
      !owner.startsWith('YOUR_') &&
      repo.isNotEmpty &&
      !repo.startsWith('YOUR_') &&
      token.isNotEmpty &&
      !token.startsWith('ghp_YOUR');

  factory ExportGithubConfig.fromJson(Map<String, dynamic> json) {
    return ExportGithubConfig(
      owner: normalizeGithubOwner(json['owner'] as String? ?? ''),
      repo: normalizeGithubRepo(json['repo'] as String? ?? ''),
      branch: (json['branch'] as String? ?? 'main').trim(),
      siteJsonPath: (json['siteJsonPath'] as String? ?? 'site.json').trim(),
      mediaFolder: (json['mediaFolder'] as String? ?? 'media').trim(),
      token: (json['token'] as String? ?? '').trim(),
    );
  }

  String get repoLabel => '$owner/$repo (branch: $branch)';

  Map<String, dynamic> toJson() => {
        'owner': owner,
        'repo': repo,
        'branch': branch,
        'siteJsonPath': siteJsonPath,
        'mediaFolder': mediaFolder,
        'token': token,
      };
}
