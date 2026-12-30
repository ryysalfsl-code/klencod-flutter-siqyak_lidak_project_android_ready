import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class LocalDatabase {
  LocalDatabase._();
  static final instance = LocalDatabase._();
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = p.join(await getDatabasesPath(), 'siqyak_lidak.db');
    _db = await openDatabase(dbPath, version: 1, onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE sync_queue (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          operation_id TEXT NOT NULL UNIQUE,
          operation_type TEXT NOT NULL,
          payload_json TEXT NOT NULL,
          status TEXT NOT NULL DEFAULT 'pending',
          attempts INTEGER NOT NULL DEFAULT 0,
          last_error TEXT,
          created_at TEXT NOT NULL
        )
      ''');
      await db.execute('''
        CREATE TABLE cached_records (
          cache_key TEXT PRIMARY KEY,
          json_value TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');
    });
    return _db!;
  }

  Future<void> enqueue(String operationId, String operationType, String payload) async {
    final db = await database;
    await db.insert('sync_queue', {
      'operation_id': operationId,
      'operation_type': operationType,
      'payload_json': payload,
      'status': 'pending',
      'created_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<Map<String, Object?>>> pending() async {
    final db = await database;
    return db.query('sync_queue',
      where: "status IN ('pending','failed')", orderBy: 'id ASC', limit: 50);
  }

  Future<void> markDone(int id) async {
    final db = await database;
    await db.update('sync_queue', {'status': 'synced'},
      where: 'id=?', whereArgs: [id]);
  }

  Future<void> markFailed(int id, String error) async {
    final db = await database;
    await db.rawUpdate(
      "UPDATE sync_queue SET status='failed', attempts=attempts+1, last_error=? WHERE id=?",
      [error, id]);
  }
}
