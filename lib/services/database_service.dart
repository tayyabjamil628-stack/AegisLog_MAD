import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/maintenance_log.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._internal();
  DatabaseService._internal();

  static Database? _database;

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
    final db = await database;
    return await db.insert(
      'maintenance_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // READ ALL (Sorted newest first by default)
  Future<List<MaintenanceLog>> getAllLogs({bool newestFirst = true}) async {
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
    final db = await database;
    return await db.delete(
      'maintenance_logs',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // COUNT (for Settings storage summary)
  Future<int> getLogCount() async {
    final db = await database;
    final result =
        await db.rawQuery('SELECT COUNT(*) as count FROM maintenance_logs');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}