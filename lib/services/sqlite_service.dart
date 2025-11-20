import 'package:sqlite3/sqlite3.dart';
import 'package:path/path.dart' as path;
import 'dart:io';
import '../models/user_model.dart';
import '../utils/logger.dart';

class SqliteService {
  static late Database _db;
  static bool _isInitialized = false;

  static Future<void> init() async {
    if (_isInitialized) {
      return;
    }

    try {
      await _checkSqliteAvailability();

      final dbPath = path.join(Directory.current.path, 'data', 'anime_bot.db');

      final dbDir = Directory(path.dirname(dbPath));
      if (!dbDir.existsSync()) {
        dbDir.createSync(recursive: true);
      }

      _db = sqlite3.open(dbPath);

      _db.execute('PRAGMA foreign_keys = ON');

      _db.execute('''
        CREATE TABLE IF NOT EXISTS users (
          id INTEGER PRIMARY KEY UNIQUE NOT NULL,
          username TEXT NOT NULL,
          first_name TEXT NOT NULL,
          last_name TEXT,
          first_seen TEXT NOT NULL,
          last_active TEXT NOT NULL,
          request_count INTEGER DEFAULT 0
        )
      ''');

      _db.execute('''
        CREATE TABLE IF NOT EXISTS stats (
          id INTEGER PRIMARY KEY,
          key TEXT UNIQUE NOT NULL,
          value TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');

      _db.execute('''
        CREATE TABLE IF NOT EXISTS broadcasts (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          admin_id INTEGER NOT NULL,
          type TEXT NOT NULL,
          text TEXT,
          buttons TEXT,
          created_at TEXT NOT NULL
        )
      ''');

      _isInitialized = true;
      Logger.info('SQLite database initialized at: $dbPath');
    } catch (e) {
      Logger.error('Failed to initialize SQLite database', e);
      rethrow;
    }
  }

  static Future<void> _checkSqliteAvailability() async {
    try {
      final result = await Process.run('which', ['sqlite3']);
      if (result.exitCode != 0) {
        throw Exception('SQLite3 not found in system PATH');
      }

      final libResult = await Process.run('ldconfig', ['-p']);
      if (libResult.exitCode != 0 ||
          !(libResult.stdout as String).contains('libsqlite3.so')) {
        throw Exception('libsqlite3.so not found in system libraries');
      }

      Logger.info('SQLite check passed');
    } catch (e) {
      Logger.error('SQLite availability check failed', e);
      rethrow;
    }
  }

  static Future<void> saveUser(AppUser user) async {
    try {
      _db.execute(
        '''
        INSERT OR REPLACE INTO users 
        (id, username, first_name, last_name, first_seen, last_active, request_count)
        VALUES (?, ?, ?, ?, ?, ?, ?)
        ''',
        [
          user.id,
          user.username,
          user.firstName,
          user.lastName,
          user.firstSeen.toIso8601String(),
          user.lastActive.toIso8601String(),
          user.requestCount,
        ],
      );
      Logger.debug('User saved: ${user.username} (ID: ${user.id})');
    } catch (e) {
      Logger.error('Failed to save user', e);
      rethrow;
    }
  }

  static AppUser? getUser(int userId) {
    try {
      final result = _db.select('SELECT * FROM users WHERE id = ?', [userId]);

      if (result.isEmpty) return null;

      final row = result.first;
      return AppUser(
        id: row['id'] as int,
        username: row['username'] as String,
        firstName: row['first_name'] as String,
        lastName: row['last_name'] as String?,
        firstSeen: DateTime.parse(row['first_seen'] as String),
        lastActive: DateTime.parse(row['last_active'] as String),
        requestCount: row['request_count'] as int,
      );
    } catch (e) {
      Logger.error('Failed to get user $userId', e);
      return null;
    }
  }

  static List<AppUser> getAllUsers() {
    try {
      final result = _db.select('SELECT * FROM users');
      return result.map((row) {
        return AppUser(
          id: row['id'] as int,
          username: row['username'] as String,
          firstName: row['first_name'] as String,
          lastName: row['last_name'] as String?,
          firstSeen: DateTime.parse(row['first_seen'] as String),
          lastActive: DateTime.parse(row['last_active'] as String),
          requestCount: row['request_count'] as int,
        );
      }).toList();
    } catch (e) {
      Logger.error('Failed to get all users', e);
      return [];
    }
  }

  static int getTotalUsers() {
    try {
      final result = _db.select('SELECT COUNT(*) as count FROM users');
      return result.first['count'] as int;
    } catch (e) {
      Logger.error('Failed to get total users count', e);
      return 0;
    }
  }

  static List<AppUser> getActiveUsers({
    Duration period = const Duration(days: 7),
  }) {
    try {
      final cutoff = DateTime.now().subtract(period);
      final result = _db.select('SELECT * FROM users WHERE last_active > ?', [
        cutoff.toIso8601String(),
      ]);

      return result.map((row) {
        return AppUser(
          id: row['id'] as int,
          username: row['username'] as String,
          firstName: row['first_name'] as String,
          lastName: row['last_name'] as String?,
          firstSeen: DateTime.parse(row['first_seen'] as String),
          lastActive: DateTime.parse(row['last_active'] as String),
          requestCount: row['request_count'] as int,
        );
      }).toList();
    } catch (e) {
      Logger.error('Failed to get active users', e);
      return [];
    }
  }

  static Future<void> incrementTotalRequests() async {
    try {
      final result = _db.select('SELECT value FROM stats WHERE key = ?', [
        'total_requests',
      ]);

      int current = 0;
      if (result.isNotEmpty) {
        current = int.parse(result.first['value'] as String);
      }

      _db.execute(
        'INSERT OR REPLACE INTO stats (key, value, updated_at) VALUES (?, ?, ?)',
        [
          'total_requests',
          (current + 1).toString(),
          DateTime.now().toIso8601String(),
        ],
      );
    } catch (e) {
      Logger.error('Failed to increment total requests', e);
    }
  }

  static int getTotalRequests() {
    try {
      final result = _db.select('SELECT value FROM stats WHERE key = ?', [
        'total_requests',
      ]);

      if (result.isEmpty) return 0;
      return int.parse(result.first['value'] as String);
    } catch (e) {
      Logger.error('Failed to get total requests', e);
      return 0;
    }
  }

  static Future<void> updateDailyStats() async {
    try {
      final today = DateTime.now().toString().substring(0, 10);
      final key = 'daily_requests_$today';

      final result = _db.select('SELECT value FROM stats WHERE key = ?', [key]);

      int current = 0;
      if (result.isNotEmpty) {
        current = int.parse(result.first['value'] as String);
      }

      _db.execute(
        'INSERT OR REPLACE INTO stats (key, value, updated_at) VALUES (?, ?, ?)',
        [key, (current + 1).toString(), DateTime.now().toIso8601String()],
      );
    } catch (e) {
      Logger.error('Failed to update daily stats', e);
    }
  }

  static Map<String, dynamic> getStatsSummary() {
    try {
      final totalUsers = getTotalUsers();
      final totalRequests = getTotalRequests();
      final activeUsers = getActiveUsers().length;

      return {
        'total_users': totalUsers,
        'total_requests': totalRequests,
        'active_users': activeUsers,
        'average_requests_per_user': totalUsers > 0
            ? totalRequests / totalUsers
            : 0,
      };
    } catch (e) {
      Logger.error('Failed to get stats summary', e);
      return {};
    }
  }

  static Future<void> clearAllData() async {
    try {
      _db.execute('DELETE FROM users');
      _db.execute('DELETE FROM stats');
      _db.execute('DELETE FROM broadcasts');
      Logger.info('All data cleared from database');
    } catch (e) {
      Logger.error('Failed to clear data', e);
      rethrow;
    }
  }

  static Future<void> cleanupInactiveUsers({
    Duration maxInactivity = const Duration(days: 365),
  }) async {
    try {
      final cutoff = DateTime.now().subtract(maxInactivity);
      _db.execute('DELETE FROM users WHERE last_active < ?', [
        cutoff.toIso8601String(),
      ]);

      Logger.info('Cleaned up inactive users');
    } catch (e) {
      Logger.error('Failed to cleanup inactive users', e);
    }
  }

  static Future<void> close() async {
    try {
      _db.dispose();
      _isInitialized = false;
      Logger.info('SQLite database closed');
    } catch (e) {
      Logger.error('Failed to close database', e);
    }
  }

  static Future<void> saveBroadcast({
    required int adminId,
    required String type,
    required String? text,
    required String? buttons,
  }) async {
    try {
      final result = _db.execute(
        '''
        INSERT INTO broadcasts (admin_id, type, text, buttons, created_at)
        VALUES (?, ?, ?, ?, ?)
        ''',
        [adminId, type, text, buttons, DateTime.now().toIso8601String()],
      );
      Logger.info('Broadcast saved');
      return result;
    } catch (e) {
      Logger.error('Failed to save broadcast', e);
      rethrow;
    }
  }
}
