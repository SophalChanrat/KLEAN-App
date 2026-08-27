import 'dart:convert';
import 'package:klean_app/core/logging/app_log.dart';

import 'package:shared_preferences/shared_preferences.dart';

class RecentSearchService {
  static const String _storageKey = 'recent_searches';
  static const String _storageBackupKey = 'recent_searches_backup_json';
  static List<String> _memoryCache = const [];

  List<String> _normalize(List<String> values) {
    return values.where((value) => value.trim().isNotEmpty).toList();
  }

  List<String> _readBackupJson(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.map((item) => item.toString()).toList();
      }
    } catch (e) {
      AppLog.d('malformed recent-search backup, ignoring', e);
      // Ignore malformed backup payloads.
    }
    return const [];
  }

  Future<void> _writeAll(SharedPreferences prefs, List<String> values) async {
    final normalized = _normalize(values);
    _memoryCache = normalized;

    await prefs.setStringList(_storageKey, normalized);
    await prefs.setString(_storageBackupKey, jsonEncode(normalized));
  }

  Future<List<String>> getRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final fromList = _normalize(prefs.getStringList(_storageKey) ?? const []);
    if (fromList.isNotEmpty) {
      _memoryCache = fromList;
      return fromList;
    }

    final fromBackup = _normalize(
      _readBackupJson(prefs.getString(_storageBackupKey)),
    );
    if (fromBackup.isNotEmpty) {
      await _writeAll(prefs, fromBackup);
      return fromBackup;
    }

    return _memoryCache;
  }

  Future<void> addRecentSearch(String term, {int maxItems = 8}) async {
    final normalized = term.trim();
    if (normalized.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final existing = prefs.getStringList(_storageKey) ?? _memoryCache;

    final deduped = existing
        .where((item) => item.trim().toLowerCase() != normalized.toLowerCase())
        .toList();
    deduped.insert(0, normalized);

    if (maxItems > 0 && deduped.length > maxItems) {
      deduped.removeRange(maxItems, deduped.length);
    }

    await _writeAll(prefs, deduped);

    await prefs.reload();
    final reloaded = _normalize(prefs.getStringList(_storageKey) ?? const []);
    if (reloaded.isNotEmpty) {
      _memoryCache = reloaded;
      return;
    }

    final fromBackup = _normalize(
      _readBackupJson(prefs.getString(_storageBackupKey)),
    );
    if (fromBackup.isNotEmpty) {
      _memoryCache = fromBackup;
    }
  }

  Future<void> removeRecentSearch(String term) async {
    final normalized = term.trim().toLowerCase();
    if (normalized.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final existing = prefs.getStringList(_storageKey) ?? _memoryCache;
    final updated = existing
        .where((item) => item.trim().toLowerCase() != normalized)
        .toList();

    await _writeAll(prefs, updated);

    await prefs.reload();
    final reloaded = _normalize(prefs.getStringList(_storageKey) ?? const []);
    _memoryCache = reloaded.isNotEmpty ? reloaded : updated;

    final fromBackup = _normalize(
      _readBackupJson(prefs.getString(_storageBackupKey)),
    );
    if (fromBackup.isNotEmpty || updated.isEmpty) {
      _memoryCache = fromBackup;
    }
  }
}
