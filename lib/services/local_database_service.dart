import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Local SQLite Database for caching Firebase data
/// Enables offline functionality and faster data access
class LocalDatabaseService {
  static Database? _database;

  /// Get database instance
  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Initialize database
  static Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'toeic_app_cache.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Create tables on first launch
  static Future<void> _onCreate(Database db, int version) async {
    // =====================
    // USER PROFILE CACHE
    // =====================
    await db.execute('''
      CREATE TABLE user_profile (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL UNIQUE,
        name TEXT,
        email TEXT,
        photo_url TEXT,
        is_guest INTEGER DEFAULT 0,
        streak INTEGER DEFAULT 0,
        total_tests INTEGER DEFAULT 0,
        last_active INTEGER,
        synced_at INTEGER
      )
    ''');

    // =====================
    // PROGRESS CACHE
    // =====================
    await db.execute('''
      CREATE TABLE progress (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        part TEXT NOT NULL,
        test_id INTEGER NOT NULL,
        score INTEGER NOT NULL,
        total INTEGER NOT NULL,
        percentage REAL NOT NULL,
        completed_at INTEGER NOT NULL,
        synced INTEGER DEFAULT 0,
        UNIQUE(user_id, part, test_id, completed_at)
      )
    ''');

    // Create index for faster queries
    await db.execute('''
      CREATE INDEX idx_progress_user_part 
      ON progress(user_id, part)
    ''');

    // =====================
    // COMPLETED TESTS CACHE
    // =====================
    await db.execute('''
      CREATE TABLE completed_tests (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        part TEXT NOT NULL,
        test_id INTEGER NOT NULL,
        best_score INTEGER,
        attempts INTEGER DEFAULT 1,
        last_attempt INTEGER,
        synced INTEGER DEFAULT 0,
        UNIQUE(user_id, part, test_id)
      )
    ''');

    // =====================
    // SETTINGS CACHE
    // =====================
    await db.execute('''
      CREATE TABLE settings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        key TEXT NOT NULL,
        value TEXT NOT NULL,
        synced INTEGER DEFAULT 0,
        UNIQUE(user_id, key)
      )
    ''');

    // =====================
    // SYNC QUEUE
    // =====================
    await db.execute('''
      CREATE TABLE sync_queue (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        action TEXT NOT NULL,
        data TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        retry_count INTEGER DEFAULT 0,
        last_error TEXT
      )
    ''');

    print('✅ Local cache database created');
  }

  /// Handle database upgrades
  static Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Handle future schema changes
    if (oldVersion < 2) {
      // Example: Add new column
      // await db.execute('ALTER TABLE user_profile ADD COLUMN new_field TEXT');
    }
  }

  // =========================
  //    UTILITY METHODS
  // =========================

  /// Clear all cached data (use on logout)
  static Future<void> clearAllCache() async {
    final db = await database;
    
    await db.delete('user_profile');
    await db.delete('progress');
    await db.delete('completed_tests');
    await db.delete('settings');
    await db.delete('sync_queue');
    
    print('✅ All cache cleared');
  }

  /// Clear cache for specific user
  static Future<void> clearUserCache(String userId) async {
    final db = await database;
    
    await db.delete('user_profile', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('progress', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('completed_tests', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('settings', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('sync_queue', where: 'user_id = ?', whereArgs: [userId]);
    
    print('✅ User cache cleared: $userId');
  }

  /// Get cache statistics
  static Future<Map<String, int>> getCacheStats(String userId) async {
    final db = await database;
    
    final profileCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM user_profile WHERE user_id = ?', [userId]),
    ) ?? 0;
    
    final progressCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM progress WHERE user_id = ?', [userId]),
    ) ?? 0;
    
    final completedCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM completed_tests WHERE user_id = ?', [userId]),
    ) ?? 0;
    
    final queueCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM sync_queue WHERE user_id = ?', [userId]),
    ) ?? 0;
    
    return {
      'profile': profileCount,
      'progress': progressCount,
      'completed': completedCount,
      'pending_sync': queueCount,
    };
  }

  /// Check if cache is empty
  static Future<bool> isCacheEmpty(String userId) async {
    final stats = await getCacheStats(userId);
    return stats.values.every((count) => count == 0);
  }

  /// Close database connection
  static Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
      print('✅ Database connection closed');
    }
  }

  /// Vacuum database to optimize storage
  static Future<void> vacuum() async {
    final db = await database;
    await db.execute('VACUUM');
    print('✅ Database vacuumed');
  }
}