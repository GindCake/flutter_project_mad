import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'models.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'ecoroute_local.db');
    return await openDatabase(
      path,
      version: 3, // Incremented version for login_events
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE locations(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            latitude REAL,
            longitude REAL,
            altitude REAL,
            timestamp TEXT,
            userId TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE user_profile(
            id TEXT PRIMARY KEY,
            displayName TEXT,
            email TEXT,
            totalPoints INTEGER,
            streakCount INTEGER,
            level TEXT,
            lastRecycleDate TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE login_events(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            timestamp TEXT,
            latitude REAL,
            longitude REAL,
            userId TEXT,
            email TEXT
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE user_profile(
              id TEXT PRIMARY KEY,
              displayName TEXT,
              email TEXT,
              totalPoints INTEGER,
              streakCount INTEGER,
              level TEXT,
              lastRecycleDate TEXT
            )
          ''');
        }
        if (oldVersion < 3) {
          await db.execute('''
            CREATE TABLE login_events(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              timestamp TEXT,
              latitude REAL,
              longitude REAL,
              userId TEXT,
              email TEXT
            )
          ''');
        }
      },
    );
  }

  // Login Events
  Future<void> recordLogin(LoginEvent event) async {
    final db = await database;
    await db.insert('login_events', event.toMap());
  }

  Future<List<LoginEvent>> getLoginHistory() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('login_events', orderBy: 'id DESC');
    return List.generate(maps.length, (i) => LoginEvent.fromMap(maps[i]));
  }

  // User Profile Methods
  Future<void> saveUser(Map<String, dynamic> userData) async {
    final db = await database;
    await db.insert('user_profile', userData, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Map<String, dynamic>?> getUser() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('user_profile', limit: 1);
    if (maps.isNotEmpty) return maps.first;
    return null;
  }

  Future<void> updatePoints(int newPoints, int newStreak, String level, String lastDate) async {
    final db = await database;
    await db.update(
      'user_profile',
      {
        'totalPoints': newPoints,
        'streakCount': newStreak,
        'level': level,
        'lastRecycleDate': lastDate
      },
      where: 'id IS NOT NULL',
    );
  }

  // Location Methods
  Future<int> insertLocation(LocationEntity location) async {
    Database db = await database;
    return await db.insert('locations', location.toMap());
  }

  Future<List<LocationEntity>> getAllLocations() async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query('locations', orderBy: 'id DESC');
    return List.generate(maps.length, (i) {
      return LocationEntity.fromMap(maps[i]);
    });
  }

  Future<void> deleteAll() async {
    Database db = await database;
    await db.delete('locations');
    await db.delete('login_events');
  }
}
