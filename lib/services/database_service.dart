import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/maintenance_log.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._internal();
  DatabaseService._internal();

  static Database? _database;

  // In-memory fallback strictly for Chrome/Web UI previews (sqflite is Android/iOS native)
  final List<MaintenanceLog> _webLogs = [];
  int _nextWebId = 1;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'aegis_log.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE maintenance_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        equipment_id TEXT NOT NULL,
        category TEXT NOT NULL,
        location TEXT NOT NULL,
        operating_state TEXT NOT NULL,
        date_formatted TEXT NOT NULL,
        updated_label TEXT NOT NULL,
        status TEXT NOT NULL,
        summary_notes TEXT NOT NULL,
        calibration_steps TEXT NOT NULL,
        baseline_spec TEXT NOT NULL,
        temperature_spec TEXT NOT NULL,
        next_reminder_label TEXT NOT NULL,
        reminder_enabled INTEGER NOT NULL DEFAULT 0,
        reminder_time TEXT,
        created_at TEXT NOT NULL
      )
    ''');
  }

  // CREATE
  Future<int> insertLog(MaintenanceLog log) async {
    if (kIsWeb) {
      final id = _nextWebId++;
      _webLogs.add(log.copyWith(id: id));
      return id;
    }
    final db = await database;
    return await db.insert(
      'maintenance_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // READ ALL
  Future<List<MaintenanceLog>> getAllLogs({bool newestFirst = true}) async {
    if (kIsWeb) {
      final list = List<MaintenanceLog>.from(_webLogs);
      list.sort((a, b) => newestFirst
          ? b.createdAt.compareTo(a.createdAt)
          : a.createdAt.compareTo(b.createdAt));
      return list;
    }
    final db = await database;
    final order = newestFirst ? 'DESC' : 'ASC';
    final maps = await db.query(
      'maintenance_logs',
      orderBy: 'created_at $order',
    );
    return maps.map((m) => MaintenanceLog.fromMap(m)).toList();
  }

  // UPDATE
  Future<int> updateLog(MaintenanceLog log) async {
    if (kIsWeb) {
      final index = _webLogs.indexWhere((e) => e.id == log.id);
      if (index == -1) return 0;
      _webLogs[index] = log;
      return 1;
    }
    final db = await database;
    return await db.update(
      'maintenance_logs',
      log.toMap(),
      where: 'id = ?',
      whereArgs: [log.id],
    );
  }

  // DELETE
  Future<int> deleteLog(int id) async {
    if (kIsWeb) {
      _webLogs.removeWhere((e) => e.id == id);
      return 1;
    }
    final db = await database;
    return await db.delete(
      'maintenance_logs',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // COUNT
  Future<int> getLogCount() async {
    if (kIsWeb) return _webLogs.length;
    final db = await database;
    final result =
        await db.rawQuery('SELECT COUNT(*) as count FROM maintenance_logs');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}