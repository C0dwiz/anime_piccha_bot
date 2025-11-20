class BotUser {
  final String id;
  final String username;
  final DateTime createdAt;
  final int waifuRequestsCount;
  final List<String> favoriteWaifus;

  BotUser({
    required this.id,
    required this.username,
    required this.createdAt,
    this.waifuRequestsCount = 0,
    this.favoriteWaifus = const [],
  });

  factory BotUser.fromJson(Map<String, dynamic> json) {
    return BotUser(
      id: json['id'],
      username: json['username'],
      createdAt: DateTime.parse(json['created_at']),
      waifuRequestsCount: json['waifu_requests_count'] ?? 0,
      favoriteWaifus: List<String>.from(json['favorite_waifus'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'created_at': createdAt.toIso8601String(),
      'waifu_requests_count': waifuRequestsCount,
      'favorite_waifus': favoriteWaifus,
    };
  }

  BotUser copyWith({
    String? username,
    int? waifuRequestsCount,
    List<String>? favoriteWaifus,
  }) {
    return BotUser(
      id: id,
      username: username ?? this.username,
      createdAt: createdAt,
      waifuRequestsCount: waifuRequestsCount ?? this.waifuRequestsCount,
      favoriteWaifus: favoriteWaifus ?? this.favoriteWaifus,
    );
  }
}
