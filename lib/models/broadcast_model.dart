import 'package:hive/hive.dart';

@HiveType(typeId: 1)
class BroadcastMessage {
  @HiveField(0)
  final String text;

  @HiveField(1)
  final List<BroadcastButton>? buttons;

  @HiveField(2)
  final String? photoUrl;

  @HiveField(3)
  final DateTime createdAt;

  BroadcastMessage({
    required this.text,
    this.buttons,
    this.photoUrl,
    required this.createdAt,
  });
}

@HiveType(typeId: 2)
class BroadcastButton {
  @HiveField(0)
  final String text;

  @HiveField(1)
  final String url;

  BroadcastButton({required this.text, required this.url});
}
