import 'dart:convert';

import 'package:khesht/utils/platform_io.dart';

import 'package:khesht/utils/platform_io.dart';

class SearchHistoryStore {
  static const maxItems = 5;
  static const _fileName = 'search_history.json';
  static Map<String, List<String>> _history = {};
  static Future<void>? _loadFuture;

  static Future<void> _ensureLoaded() {
    return _loadFuture ??= _readFromDisk();
  }

  static Future<void> _readFromDisk() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$_fileName');
      if (!await file.exists()) return;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) return;
      _history = decoded.map((key, value) {
        final items = value is List
            ? value
                  .whereType<String>()
                  .map((item) => item.trim())
                  .where((item) => item.isNotEmpty)
                  .take(maxItems)
                  .toList()
            : <String>[];
        return MapEntry(key.toString(), items);
      });
    } catch (_) {
      _history = {};
    }
  }

  static Future<List<String>> load(String scope) async {
    await _ensureLoaded();
    return List.unmodifiable(_history[scope] ?? const <String>[]);
  }

  static Future<void> add(String scope, String value) async {
    final query = value.trim();
    if (query.isEmpty) return;
    await _ensureLoaded();
    final items = [...(_history[scope] ?? const <String>[])];
    items.remove(query);
    items.insert(0, query);
    _history[scope] = items.take(maxItems).toList();
    await _writeToDisk();
  }

  static Future<void> _writeToDisk() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$_fileName');
      await file.writeAsString(jsonEncode(_history));
    } catch (_) {
      // جست‌وجو نباید به‌دلیل خطای ذخیره‌سازی متوقف شود.
    }
  }
}
