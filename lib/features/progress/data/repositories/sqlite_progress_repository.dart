import 'package:kanban/features/activities/domain/activity.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../domain/repositories/progress_repository.dart';
import '../models/progress_activity_row.dart';

typedef DatabaseOpener = Future<Database> Function();

class SqliteProgressRepository implements ProgressRepository {
  SqliteProgressRepository({DatabaseOpener? openDatabase})
    : _openDatabase = openDatabase ?? _openDefaultDatabase;

  static const String tableName = 'progress';
  static const int schemaVersion = 1;

  final DatabaseOpener _openDatabase;
  Future<Database>? _database;

  Future<Database> get _db => _database ??= _openDatabase();

  static Future<Database> _openDefaultDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = p.join(databasesPath, 'kanban_progress.db');

    return openDatabase(
      path,
      version: schemaVersion,
      onCreate: createSchema,
    );
  }

  static Future<void> createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableName (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        status TEXT NOT NULL,
        planned_hours REAL NOT NULL,
        spent_hours REAL NOT NULL,
        saved_at INTEGER NOT NULL
      )
    ''');
  }

  @override
  Future<List<Activity>> loadAll() async {
    final db = await _db;
    final rows = await db.query(tableName, orderBy: 'saved_at DESC');
    return rows.map(activityFromRow).toList();
  }

  @override
  Future<bool> isInProgress(String activityId) async {
    final db = await _db;
    final rows = await db.query(
      tableName,
      columns: const ['id'],
      where: 'id = ?',
      whereArgs: [activityId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  @override
  Future<void> add(Activity activity, {DateTime? savedAt}) async {
    final db = await _db;
    await db.insert(
      tableName,
      activity.toRow(savedAt: savedAt ?? DateTime.now()),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> remove(String activityId) async {
    final db = await _db;
    await db.delete(
      tableName,
      where: 'id = ?',
      whereArgs: [activityId],
    );
  }
}
