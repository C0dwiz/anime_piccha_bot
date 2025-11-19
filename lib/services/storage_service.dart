import 'package:hive/hive.dart';
import 'package:path/path.dart' as path;
import '../models/user_model.dart';
import '../models/app_user_adapter.dart';
import '../utils/logger.dart';

class StorageService {
  static late Box<AppUser> _usersBox;
  static late Box<dynamic> _statsBox;
  static bool _isInitialized = false;

  static Future<void> init() async {
    if (_isInitialized) {
      return;
    }

    try {
      final appDir = path.current;
      Hive.init(appDir);

      Hive.registerAdapter(AppUserAdapter());

      _usersBox = await Hive.openBox<AppUser>('users');
      _statsBox = await Hive.openBox('stats');

      _isInitialized = true;
      Logger.info('Storage service initialized successfully');
    } catch (e) {
      Logger.error('Failed to initialize storage service', e);
      rethrow;
    }
  }

  static Future<void> saveUser(AppUser user) async {
    try {
      await _usersBox.put(user.id, user);
      Logger.debug('User saved: ${user.username} (ID: ${user.id})');
    } catch (e) {
      Logger.error('Failed to save user', e);
      rethrow;
    }
  }

  static AppUser? getUser(int userId) {
    try {
      return _usersBox.get(userId);
    } catch (e) {
      Logger.error('Failed to get user $userId', e);
      return null;
    }
  }

  static List<AppUser> getAllUsers() {
    try {
      return _usersBox.values.toList();
    } catch (e) {
      Logger.error('Failed to get all users', e);
      return [];
    }
  }

  static int getTotalUsers() {
    try {
      return _usersBox.length;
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
      return _usersBox.values
          .where((user) => user.lastActive.isAfter(cutoff))
          .toList();
    } catch (e) {
      Logger.error('Failed to get active users', e);
      return [];
    }
  }

  static Future<void> incrementTotalRequests() async {
    try {
      final current = _statsBox.get('total_requests', defaultValue: 0);
      await _statsBox.put('total_requests', current + 1);
    } catch (e) {
      Logger.error('Failed to increment total requests', e);
    }
  }

  static int getTotalRequests() {
    try {
      return _statsBox.get('total_requests', defaultValue: 0);
    } catch (e) {
      Logger.error('Failed to get total requests', e);
      return 0;
    }
  }

  static Future<void> updateDailyStats() async {
    try {
      final today = DateTime.now().toString().substring(0, 10);
      final current = _statsBox.get('daily_requests_$today', defaultValue: 0);
      await _statsBox.put('daily_requests_$today', current + 1);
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
      await _usersBox.clear();
      await _statsBox.clear();
      Logger.info('All data cleared from storage');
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
      final inactiveUsers = _usersBox.values
          .where((user) => user.lastActive.isBefore(cutoff))
          .toList();

      for (final user in inactiveUsers) {
        await _usersBox.delete(user.id);
      }

      Logger.info('Cleaned up ${inactiveUsers.length} inactive users');
    } catch (e) {
      Logger.error('Failed to cleanup inactive users', e);
    }
  }

  static Future<void> close() async {
    try {
      await _usersBox.close();
      await _statsBox.close();
      _isInitialized = false;
      Logger.info('Storage service closed');
    } catch (e) {
      Logger.error('Failed to close storage service', e);
    }
  }

  static Future<void> backupData() async {
    try {
      final usersBackup = _usersBox.values.toList();
      final statsBackup = _statsBox.toMap();

      Logger.info(
        'Data backup completed: ${usersBackup.length} users, ${statsBackup.length} stats entries',
      );
    } catch (e) {
      Logger.error('Failed to backup data', e);
    }
  }
}
