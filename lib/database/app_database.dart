import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();

    final path = join(dbPath, 'poi_map.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDatabase,
    );
  }

  static Future<void> _createDatabase(
    Database db,
    int version,
  ) async {
    await db.execute('''
      CREATE TABLE pois (
        id TEXT PRIMARY KEY,
        title TEXT,
        address TEXT,
        latitude REAL,
        longitude REAL,
        history TEXT,
        information TEXT,
        tags TEXT,
        created_at TEXT,
        updated_at TEXT,
        sync_status TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE poi_photos (
        id TEXT PRIMARY KEY,
        poi_id TEXT,
        local_path TEXT,
        drive_file_id TEXT,
        created_at TEXT,
        sync_status TEXT
      )
    ''');
  }
  
  static Future<List<Map<String, dynamic>>> searchPois(String query) async {
    final db = await database;
    final searchQuery = '%$query%';

    return await db.query(
      'pois',
      where: '''
        title LIKE ?
        OR address LIKE ?
        OR history LIKE ?
        OR information LIKE ?
        OR tags LIKE ?
      ''',
      whereArgs: [
        searchQuery,
        searchQuery,
        searchQuery,
        searchQuery,
        searchQuery,
      ],
    );
  }
}