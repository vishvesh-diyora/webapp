import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:webapp/features/export_admin/export_runtime_config.dart';

/// Publishes [site.json] and media files to GitHub (used by /admin Save).
class ExportGithubService {
  ExportGithubService(this.config);

  final ExportGithubConfig config;

  Uri _contentsApi(String path, {bool withBranchRef = false}) {
    final encodedPath = path
        .split('/')
        .where((segment) => segment.isNotEmpty)
        .map(Uri.encodeComponent)
        .join('/');
    final pathUrl =
        '/repos/${Uri.encodeComponent(config.owner)}/${Uri.encodeComponent(config.repo)}/contents/$encodedPath';
    if (withBranchRef && config.branch.isNotEmpty) {
      return Uri.https('api.github.com', pathUrl, {'ref': config.branch});
    }
    return Uri.https('api.github.com', pathUrl);
  }

  Map<String, String> get _headers => {
        'Authorization': 'Bearer ${config.token}',
        'Accept': 'application/vnd.github+json',
        'X-GitHub-Api-Version': '2022-11-28',
      };

  Future<String> uploadBytes({
    required List<int> bytes,
    required String fileName,
    String? commitMessage,
  }) async {
    final path = '${config.mediaFolder}/$fileName';
    final body = {
      'message': commitMessage ?? 'Upload $fileName',
      'content': base64Encode(bytes),
      'branch': config.branch,
    };
    final existingSha = await _shaForPath(path);
    if (existingSha != null) body['sha'] = existingSha;

    final response = await http.put(
      _contentsApi(path),
      headers: _headers,
      body: jsonEncode(body),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw StateError(
        _formatGithubFailure(
          'upload',
          response.statusCode,
          response.body,
          targetRepo: config.repoLabel,
          targetPath: path,
        ),
      );
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final content = decoded['content'] as Map<String, dynamic>?;
    final download = content?['download_url'] as String?;
    if (download != null && download.isNotEmpty) return download;
    return 'https://raw.githubusercontent.com/${config.owner}/${config.repo}/${config.branch}/$path';
  }

  Future<void> publishSiteJson(Map<String, dynamic> siteJson) async {
    final path = config.siteJsonPath;
    final encoded = utf8.encode(const JsonEncoder.withIndent('  ').convert(siteJson));
    final body = {
      'message': 'Update site content',
      'content': base64Encode(encoded),
      'branch': config.branch,
    };
    final existingSha = await _shaForPath(path);
    if (existingSha != null) body['sha'] = existingSha;

    final response = await http.put(
      _contentsApi(path),
      headers: _headers,
      body: jsonEncode(body),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw StateError(
        _formatGithubFailure(
          'site.json update',
          response.statusCode,
          response.body,
          targetRepo: config.repoLabel,
          targetPath: path,
        ),
      );
    }
  }

  static String _formatGithubFailure(
    String action,
    int status,
    String body, {
    String? targetRepo,
    String? targetPath,
  }) {
    final lower = body.toLowerCase();
    final where = targetRepo == null
        ? ''
        : ' Target: $targetRepo${targetPath == null ? '' : ', file: $targetPath'}.';
    if (status == 403 && lower.contains('resource not accessible by personal access token')) {
      return 'GitHub blocked the save (403). Having site.json in the repo is not enough — the token '
          'must allow writing file contents via the API.$where '
          'Fix: fine-grained token → this repository selected → Contents: Read and write '
          '(or use a classic token with the repo scope). Update github_token in Remote Config '
          'and Publish, then reload /admin.';
    }
    if (status == 404) {
      return 'GitHub could not find the repo or file for $action (404). Check github_owner, '
          'github_repo, github_branch, and github_site_json_path in Remote Config.';
    }
    if (status == 401) {
      return 'GitHub rejected the token (401). Check github_token in Remote Config and publish again.';
    }
    return 'GitHub $action failed ($status):$where $body';
  }

  Future<String?> _shaForPath(String path) async {
    final response = await http.get(_contentsApi(path, withBranchRef: true), headers: _headers);
    if (response.statusCode == 404) return null;
    if (response.statusCode == 403) {
      throw StateError(
        _formatGithubFailure(
          'read $path',
          response.statusCode,
          response.body,
          targetRepo: config.repoLabel,
          targetPath: path,
        ),
      );
    }
    if (response.statusCode != 200) return null;
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return decoded['sha'] as String?;
  }
}
