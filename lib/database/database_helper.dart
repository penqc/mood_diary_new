import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/mood_entry.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  static const int _databaseVersion = 2;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'mood_diary.db');
    return await openDatabase(
      path,
      version: _databaseVersion, // 更新版本号
      onCreate: _onCreate,
      onUpgrade: _onUpgrade, // 添加升级方法
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE mood_entries(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        mood TEXT NOT NULL,
        note TEXT NOT NULL,
        date TEXT NOT NULL,
        imagePaths TEXT
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // 从版本1升级到版本2：添加imagePaths列
      await db.execute('ALTER TABLE mood_entries ADD COLUMN imagePaths TEXT');
    }
  }

  Future<int> insertEntry(MoodEntry entry) async {
    Database db = await database;
    return await db.insert('mood_entries', entry.toMap());
  }

  // 根据ID删除单条记录
  Future<int> deleteEntry(int id) async {
    Database db = await database;
    return await db.delete(
      'mood_entries',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

// 批量删除多条记录
  Future<int> deleteEntries(List<int> ids) async {
    if (ids.isEmpty) return 0;

    Database db = await database;
    String placeholders = List.filled(ids.length, '?').join(',');

    return await db.delete(
      'mood_entries',
      where: 'id IN ($placeholders)',
      whereArgs: ids,
    );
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