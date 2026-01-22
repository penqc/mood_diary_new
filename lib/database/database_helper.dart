import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/mood_entry.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'mood_diary.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE mood_entries(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        mood TEXT NOT NULL,
        note TEXT NOT NULL,
        date TEXT NOT NULL,
        imagePath TEXT
      )
    ''');
  }

  Future<int> insertEntry(MoodEntry entry) async {
    Database db = await database;
    return await db.insert('mood_entries', entry.toMap());
  }

  Future<List<MoodEntry>> getAllEntries() async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query('mood_entries');
    return List.generate(maps.length, (i) => MoodEntry.fromMap(maps[i]));
  }

  Future<List<MoodEntry>> getEntriesByDate(DateTime date) async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query(
      'mood_entries',
      where: 'date LIKE ?',
      whereArgs: ['${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}%'],
    );
    return List.generate(maps.length, (i) => MoodEntry.fromMap(maps[i]));
  }

  Future<Map<String, int>> getMoodStats() async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT mood, COUNT(*) as count 
      FROM mood_entries 
      GROUP BY mood
    ''');
    Map<String, int> stats = {};
    for (var map in maps) {
      stats[map['mood']] = map['count'];
    }
    return stats;
  }
}