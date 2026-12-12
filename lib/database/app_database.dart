import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../core/constants/app_constants.dart';
import '../shared/models/calculation_entry.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Future<Database> get database async {
    final existing = _db;
    if (existing != null) return existing;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dir = await _resolveDbDirectory();
    final path = p.join(dir, AppConstants.dbName);
    return openDatabase(
      path,
      version: 2,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createV1(db);
        await _createV2(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await _runMigrations(db, oldVersion, newVersion);
      },
    );
  }

  Future<String> _resolveDbDirectory() async {
    if (kIsWeb) {
      throw UnsupportedError('Web is not supported for SQLite storage.');
    }
    if (Platform.isAndroid || Platform.isIOS) {
      return getDatabasesPath();
    }
    try {
      final supportDir = await getApplicationSupportDirectory();
      final dir = Directory(p.join(supportDir.path, 'calcula'));
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      return dir.path;
    } catch (_) {
      final dir = Directory(p.join(Directory.systemTemp.path, 'calcula'));
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      return dir.path;
    }
  }

  Future<void> _createV1(Database db) async {
    await db.execute('''
      CREATE TABLE calculation_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        expression TEXT NOT NULL,
        result TEXT NOT NULL,
        calculation_mode TEXT,
        angle_mode TEXT,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_history_created_at ON calculation_history(created_at DESC)');
    await db.execute('CREATE INDEX idx_history_mode ON calculation_history(calculation_mode)');

    await db.execute('''
      CREATE TABLE app_settings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        setting_key TEXT UNIQUE NOT NULL,
        setting_value TEXT,
        updated_at TEXT
      )
    ''');
    await db.execute('CREATE INDEX idx_settings_key ON app_settings(setting_key)');
  }

  Future<void> _createV2(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS custom_themes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        theme_name TEXT NOT NULL,
        description TEXT,
        theme_data TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS customization_profiles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        profile_name TEXT NOT NULL,
        profile_data TEXT NOT NULL,
        is_default INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _runMigrations(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 1) {
      await _createV1(db);
    }
    if (oldVersion < 2) {
      await _createV2(db);
    }
  }

  // --- History ---
  Future<int> insertHistory(CalculationEntry entry) async {
    final db = await database;
    return db.insert('calculation_history', {
      'expression': entry.expression,
      'result': entry.result,
      'calculation_mode': entry.calculationMode,
      'angle_mode': entry.angleMode,
      'created_at': entry.createdAt.toIso8601String(),
    });
  }

  Future<List<CalculationEntry>> getHistory({
    String? mode,
    String? query,
    bool newestFirst = true,
    int limit = 200,
  }) async {
    final db = await database;
    final where = <String>[];
    final args = <Object>[];

    if (mode != null && mode.isNotEmpty && mode != 'all') {
      where.add('calculation_mode = ?');
      args.add(mode);
    }
    if (query != null && query.trim().isNotEmpty) {
      where.add('(expression LIKE ? OR result LIKE ?)');
      final q = '%${query.trim()}%';
      args.add(q);
      args.add(q);
    }

    final rows = await db.query(
      'calculation_history',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'created_at ${newestFirst ? 'DESC' : 'ASC'}',
      limit: limit,
    );
    return rows.map(CalculationEntry.fromMap).toList();
  }

  Future<void> deleteHistory(int id) async {
    final db = await database;
    await db.delete('calculation_history', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearHistory() async {
    final db = await database;
    await db.delete('calculation_history');
  }

  // --- Settings ---
  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert('app_settings', {
      'setting_key': key,
      'setting_value': value,
      'updated_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<String?> getSetting(String key) async {
    final db = await database;
    final rows = await db.query(
      'app_settings',
      columns: ['setting_value'],
      where: 'setting_key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['setting_value'] as String?;
  }

  Future<Map<String, String>> getAllSettings() async {
    final db = await database;
    final rows = await db.query('app_settings');
    final map = <String, String>{};
    for (final row in rows) {
      final key = row['setting_key'] as String?;
      final value = row['setting_value'] as String?;
      if (key != null && value != null) {
        map[key] = value;
      }
    }
    return map;
  }

  Future<void> saveSettingsMap(Map<String, String> settings) async {
    final db = await database;
    final batch = db.batch();
    final now = DateTime.now().toIso8601String();
    settings.forEach((key, value) {
      batch.insert('app_settings', {
        'setting_key': key,
        'setting_value': value,
        'updated_at': now,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
    await batch.commit(noResult: true);
  }

  // --- Custom themes ---
  Future<int> insertCustomTheme(Map<String, dynamic> theme) async {
    final db = await database;
    return db.insert('custom_themes', theme);
  }

  Future<List<Map<String, dynamic>>> getCustomThemes() async {
    final db = await database;
    return db.query('custom_themes', orderBy: 'updated_at DESC');
  }

  Future<void> updateCustomTheme(int id, Map<String, dynamic> theme) async {
    final db = await database;
    await db.update('custom_themes', theme, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteCustomTheme(int id) async {
    final db = await database;
    await db.delete('custom_themes', where: 'id = ?', whereArgs: [id]);
  }

  // --- Profiles ---
  Future<int> insertProfile(Map<String, dynamic> profile) async {
    final db = await database;
    return db.insert('customization_profiles', profile);
  }

  Future<List<Map<String, dynamic>>> getProfiles() async {
    final db = await database;
    return db.query('customization_profiles', orderBy: 'updated_at DESC');
  }

  Future<void> updateProfile(int id, Map<String, dynamic> profile) async {
    final db = await database;
    await db.update('customization_profiles', profile, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteProfile(int id) async {
    final db = await database;
    await db.delete('customization_profiles', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    final db = _db;
    if (db != null) {
      await db.close();
      _db = null;
    }
  }
}
