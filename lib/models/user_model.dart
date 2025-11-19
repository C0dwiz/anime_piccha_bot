import 'package:hive/hive.dart';

@HiveType(typeId: 0)
class AppUser {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String username;

  @HiveField(2)
  final String firstName;

  @HiveField(3)
  final String? lastName;

  @HiveField(4)
  final DateTime firstSeen;

  @HiveField(5)
  DateTime lastActive;

  @HiveField(6)
  int requestCount;

  AppUser({
    required this.id,
    required this.username,
    required this.firstName,
    this.lastName,
    required this.firstSeen,
    required this.lastActive,
    this.requestCount = 0,
  });

  factory AppUser.fromTelegramUser(dynamic user) {
    return AppUser(
      id: user.id,
      username: user.username ?? 'unknown',
      firstName: user.firstName ?? '',
      lastName: user.lastName,
      firstSeen: DateTime.now(),
      lastActive: DateTime.now(),
      requestCount: 0,
    );
  }

  void updateActivity() {
    lastActive = DateTime.now();
    requestCount++;
  }

  @override
  String toString() {
    return 'AppUser{id: $id, username: $username, firstName: $firstName, requestCount: $requestCount}';
  }
}
