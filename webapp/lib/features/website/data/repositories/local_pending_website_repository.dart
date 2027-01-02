import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:webapp/features/website/domain/entities/pending_website_order.dart';
import 'package:webapp/features/website/domain/repositories/pending_website_repository.dart';

class LocalPendingWebsiteRepository implements PendingWebsiteRepository {
  LocalPendingWebsiteRepository(this._prefs);

  final SharedPreferences _prefs;
  static const _storageKey = 'pending_website_orders_v1';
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
  Future<List<PendingWebsiteOrder>> fetchPendingOrders() async {
    final rows = _readRows();
    rows.sort((a, b) {
      final aTime = DateTime.tryParse(a['updated_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final bTime = DateTime.tryParse(b['updated_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0);
      return bTime.compareTo(aTime);
    });
    return rows.map((row) => PendingWebsiteOrder.fromJson(row)).toList();
  }

  @override
  Future<PendingWebsiteOrder> savePendingOrder({
    required int categoryType,
    required int templateType,
    required String categoryTitle,
    required String templateName,
    String? existingId,
  }) async {
    final rows = _readRows();
    final now = DateTime.now();
    final id = existingId ?? _uuid.v4();
    final order = PendingWebsiteOrder(
      id: id,
      categoryType: categoryType,
      templateType: templateType,
      categoryTitle: categoryTitle,
      templateName: templateName,
      updatedAt: now,
    );

    final existingIndex = rows.indexWhere((r) => r['id'] == id);
    if (existingIndex >= 0) {
      rows[existingIndex] = order.toJson();
    } else {
      rows.add(order.toJson());
    }
    await _writeRows(rows);
    return order;
  }

  @override
  Future<void> deletePendingOrder(String id) async {
    final rows = _readRows();
    rows.removeWhere((r) => r['id'] == id);
    await _writeRows(rows);
  }
}