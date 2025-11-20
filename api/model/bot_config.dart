class BotConfig {
  final String apiKey;
  final int maxRequestsPerHour;
  final bool nsfwAllowed;
  final List<String> allowedCategories;
  final String defaultCategory;
  final int cacheDuration;

  BotConfig({
    required this.apiKey,
    this.maxRequestsPerHour = 100,
    this.nsfwAllowed = false,
    this.allowedCategories = const ['waifu', 'neko', 'shinobu'],
    this.defaultCategory = 'waifu',
    this.cacheDuration = 300, // 5 minutes
  });

  factory BotConfig.fromJson(Map<String, dynamic> json) {
    return BotConfig(
      apiKey: json['api_key'],
      maxRequestsPerHour: json['max_requests_per_hour'] ?? 100,
      nsfwAllowed: json['nsfw_allowed'] ?? false,
      allowedCategories: List<String>.from(
        json['allowed_categories'] ?? ['waifu'],
      ),
      defaultCategory: json['default_category'] ?? 'waifu',
      cacheDuration: json['cache_duration'] ?? 300,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'api_key': apiKey,
      'max_requests_per_hour': maxRequestsPerHour,
      'nsfw_allowed': nsfwAllowed,
      'allowed_categories': allowedCategories,
      'default_category': defaultCategory,
      'cache_duration': cacheDuration,
    };
  }
}
