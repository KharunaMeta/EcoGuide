import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class CacheEntry {
  const CacheEntry(this.payload, this.updatedAt);
  final dynamic payload; // decoded JSON
  final DateTime updatedAt;
}

/// SQLite key/value cache for offline browsing.
///
/// One table (`cache_entries`) keeps the interface tiny and lets the team add
/// new cached resources (e.g. 'waste_items', 'centres') without migrations.
/// Every method swallows storage errors: a broken cache must never crash the app.
class CacheDatabase {
  Database? _db;

  Future<Database> _open() async {
    final existing = _db;
    if (existing != null) return existing;
    final dir = await getDatabasesPath();
    final db = await openDatabase(
      p.join(dir, 'ecoguide_cache.db'),
      version: 1,
      onCreate: (db, _) => db.execute(
        'CREATE TABLE cache_entries('
        'cache_key TEXT PRIMARY KEY, '
        'payload TEXT NOT NULL, '
        'updated_at INTEGER NOT NULL)',
      ),
    );
    _db = db;
    return db;
  }

  Future<void> put(String key, Object jsonEncodable) async {
    try {
      final db = await _open();
      await db.insert(
        'cache_entries',
        {
          'cache_key': key,
          'payload': jsonEncode(jsonEncodable),
          'updated_at': DateTime.now().millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (_) {}
  }

  Future<CacheEntry?> get(String key) async {
    try {
      final db = await _open();
      final rows = await db.query('cache_entries', where: 'cache_key = ?', whereArgs: [key], limit: 1);
      if (rows.isEmpty) return null;
      final row = rows.first;
      return CacheEntry(
        jsonDecode(row['payload']! as String),
        DateTime.fromMillisecondsSinceEpoch(row['updated_at']! as int),
      );
    } catch (_) {
      return null;
    }
  }

  /// Most recent successful synchronisation across all cached resources.
  Future<DateTime?> lastSync() async {
    try {
      final db = await _open();
      final rows = await db.rawQuery('SELECT MAX(updated_at) AS t FROM cache_entries');
      final t = rows.first['t'] as int?;
      return t == null ? null : DateTime.fromMillisecondsSinceEpoch(t);
    } catch (_) {
      return null;
    }
  }

  Future<int> entryCount() async {
    try {
      final db = await _open();
      return Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM cache_entries')) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<void> clear() async {
    try {
      final db = await _open();
      await db.delete('cache_entries');
    } catch (_) {}
  }
}
