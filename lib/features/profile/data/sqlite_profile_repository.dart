import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../domain/entities/profile.dart';
import '../domain/repositories/profile_repository.dart';
import 'profile_json.dart';

class SqliteProfileRepository implements ProfileRepository {
  SqliteProfileRepository({
    Database? database,
    SharedPreferencesAsync? legacyPreferences,
  }) : _providedDatabase = database,
       _legacyPreferences = legacyPreferences;

  static const String _legacyKey = 'profile';
  static const String _databaseName = 'kanban_profile.db';
  static bool _ffiFactoryInitialized = false;

  final Database? _providedDatabase;
  SharedPreferencesAsync? _legacyPreferences;
  Future<Database>? _databaseFuture;

  SharedPreferencesAsync get _legacyStore =>
      _legacyPreferences ??= SharedPreferencesAsync();

  Future<Database> get _database {
    if (_providedDatabase case final database?) {
      return Future.value(database);
    }
    return _databaseFuture ??= _openDatabase();
  }

  Future<Database> _openDatabase() async {
    _initializeDatabaseFactory();
    final databasesPath = await getDatabasesPath();
    return openDatabase(
      path.join(databasesPath, _databaseName),
      version: 1,
      onCreate: (database, _) async {
        await database.execute('''
          CREATE TABLE profile (
            id INTEGER NOT NULL PRIMARY KEY CHECK (id = 1),
            name TEXT,
            project TEXT
          )
        ''');
      },
    );
  }

  static void _initializeDatabaseFactory() {
    if (_ffiFactoryInitialized ||
        kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.linux &&
            defaultTargetPlatform != TargetPlatform.windows)) {
      return;
    }

    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    _ffiFactoryInitialized = true;
  }

  @override
  Future<Profile> load() async {
    final database = await _database;
    final rows = await database.query(
      'profile',
      columns: const ['name', 'project'],
      where: 'id = ?',
      whereArgs: const [1],
      limit: 1,
    );
    if (rows.isNotEmpty) {
      return profileFromJson(rows.single);
    }

    final legacyProfile = await _readLegacyProfile();
    final profile = legacyProfile ?? Profile.empty;
    await database.insert('profile', {
      'id': 1,
      ...profile.toJson(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    if (legacyProfile != null) {
      await _legacyStore.remove(_legacyKey);
    }
    return profile;
  }

  Future<Profile?> _readLegacyProfile() async {
    final stored = await _legacyStore.getString(_legacyKey);
    if (stored == null) {
      return Profile.empty;
    }

    try {
      final decoded = jsonDecode(stored);
      if (decoded is Map<String, Object?>) {
        return profileFromJson(decoded);
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  @override
  Future<void> save(Profile profile) async {
    final database = await _database;
    await database.insert('profile', {
      'id': 1,
      ...profile.toJson(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
