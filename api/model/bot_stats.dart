class BotStats {
  final int totalRequests;
  final int successfulRequests;
  final int failedRequests;
  final int uniqueUsers;
  final Map<String, int> categoryUsage;
  final DateTime lastUpdated;

  BotStats({
    required this.totalRequests,
    required this.successfulRequests,
    required this.failedRequests,
    required this.uniqueUsers,
    required this.categoryUsage,
    required this.lastUpdated,
  });

  factory BotStats.fromJson(Map<String, dynamic> json) {
    return BotStats(
      totalRequests: json['total_requests'] ?? 0,
      successfulRequests: json['successful_requests'] ?? 0,
      failedRequests: json['failed_requests'] ?? 0,
      uniqueUsers: json['unique_users'] ?? 0,
      categoryUsage: Map<String, int>.from(json['category_usage'] ?? {}),
      lastUpdated: DateTime.parse(json['last_updated']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_requests': totalRequests,
      'successful_requests': successfulRequests,
      'failed_requests': failedRequests,
      'unique_users': uniqueUsers,
      'category_usage': categoryUsage,
      'last_updated': lastUpdated.toIso8601String(),
    };
  }

  double get successRate {
    return totalRequests > 0 ? successfulRequests / totalRequests : 0.0;
  }

  BotStats copyWith({
    int? totalRequests,
    int? successfulRequests,
    int? failedRequests,
    int? uniqueUsers,
    Map<String, int>? categoryUsage,
    DateTime? lastUpdated,
  }) {
    return BotStats(
      totalRequests: totalRequests ?? this.totalRequests,
      successfulRequests: successfulRequests ?? this.successfulRequests,
      failedRequests: failedRequests ?? this.failedRequests,
      uniqueUsers: uniqueUsers ?? this.uniqueUsers,
      categoryUsage: categoryUsage ?? this.categoryUsage,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}
