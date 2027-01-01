import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:webapp/features/website/domain/entities/hosted_site_link.dart';
import 'package:webapp/features/website/domain/repositories/hosted_site_repository.dart';
import 'package:webapp/features/website/domain/site_url_utils.dart';

class LocalHostedSiteRepository implements HostedSiteRepository {
  LocalHostedSiteRepository(this._prefs);

  final SharedPreferences _prefs;
  static const _storageKey = 'hosted_site_links_v1';
  final _uuid = const Uuid();

  List<Map<String, dynamic>> _readRows() {
    final raw = _prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map>()
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
  }

  Future<void> _writeRows(List<Map<String, dynamic>> rows) async {
    await _prefs.setString(_storageKey, jsonEncode(rows));
  }

  @override
  Future<List<HostedSiteLink>> fetchHostedSites() async {
    final rows = _readRows();
    rows.sort((a, b) {
      final aTime = DateTime.tryParse(a['updated_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final bTime = DateTime.tryParse(b['updated_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0);
      return bTime.compareTo(aTime);
    });
    return rows.map((row) => HostedSiteLink.fromJson(row)).toList();
  }

  @override
  Future<HostedSiteLink> addHostedSite({
    required String url,
    String? displayName,
  }) async {
    final normalized = normalizeSiteUrl(url);
    final rows = _readRows();
    final existing = rows.indexWhere((r) => normalizeSiteUrl(r['url'] as String) == normalized);
    final now = DateTime.now();
    final id = existing >= 0 ? rows[existing]['id'] as String : _uuid.v4();
    final name = (displayName?.trim().isNotEmpty == true)
        ? displayName!.trim()
        : defaultDisplayNameForUrl(normalized);

    final link = HostedSiteLink(
      id: id,
      url: normalized,
      displayName: name,
      updatedAt: now,
    );

    if (existing >= 0) {
      rows[existing] = link.toJson();
    } else {
      rows.add(link.toJson());
    }
    await _writeRows(rows);
    return link;
  }

  @override
  Future<void> deleteHostedSite(String id) async {
    final rows = _readRows();
    rows.removeWhere((r) => r['id'] == id);
    await _writeRows(rows);
  }
}