import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance =
      DatabaseHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'fitness.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE diet (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        food TEXT,
        quantity TEXT,
        calories INTEGER,
        date TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE workouts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        duration INTEGER,
        calories INTEGER,
        date TEXT
      )
    ''');
  }

  // ===================== DIET METHODS =====================

  Future<int> addDiet(Map<String, dynamic> row) async {
    final db = await database;
    return await db.insert('diet', row);
  }

  Future<List<Map<String, dynamic>>> getDiet() async {
    final db = await database;
    return await db.query('diet', orderBy: 'id DESC');
  }

  // ===================== WORKOUT METHODS =====================

  Future<int> addWorkout(Map<String, dynamic> row) async {
    final db = await database;
    return await db.insert('workouts', row);
  }

  Future<List<Map<String, dynamic>>> getWorkouts() async {
    final db = await database;
    return await db.query('workouts', orderBy: 'id DESC');
  }
}
