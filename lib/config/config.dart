import 'dart:io';
import 'package:yaml/yaml.dart';
import '../utils/logger.dart';

class BotConfig {
  final String botToken;
  final List<int> adminIds;
  final String waifuApiUrl;
  final bool logErrors;
  final bool enableStats;
  final int cleanupIntervalDays;
  final int maxInactivityDays;

  BotConfig({
    required this.botToken,
    required this.adminIds,
    this.waifuApiUrl = 'https://api.waifu.pics/sfw/waifu',
    this.logErrors = true,
    this.enableStats = true,
    this.cleanupIntervalDays = 30,
    this.maxInactivityDays = 365,
  });

  factory BotConfig.fromYaml(String filePath) {
    try {
      final file = File(filePath);
      if (!file.existsSync()) {
        throw FileSystemException('Config file not found', filePath);
      }

      final yamlString = file.readAsStringSync();
      final yamlMap = loadYaml(yamlString) as Map<dynamic, dynamic>;

      if (yamlMap['bot_token'] == null) {
        throw Exception('bot_token is required in config.yaml');
      }

      if (yamlMap['admin_ids'] == null) {
        throw Exception('admin_ids is required in config.yaml');
      }

      return BotConfig(
        botToken: yamlMap['bot_token'] as String,
        adminIds: List<int>.from(yamlMap['admin_ids'] as List),
        waifuApiUrl:
            yamlMap['waifu_api_url'] as String? ??
            'https://api.waifu.pics/sfw/waifu',
        logErrors: yamlMap['log_errors'] as bool? ?? true,
        enableStats: yamlMap['enable_stats'] as bool? ?? true,
        cleanupIntervalDays: yamlMap['cleanup_interval_days'] as int? ?? 30,
        maxInactivityDays: yamlMap['max_inactivity_days'] as int? ?? 365,
      );
    } on FileSystemException catch (e) {
      Logger.error('Config file error', e);
      rethrow;
    } catch (e) {
      Logger.error('Failed to parse config file', e);
      rethrow;
    }
  }

  factory BotConfig.fromEnvironment() {
    final botToken = const String.fromEnvironment('BOT_TOKEN');
    final adminIds = const String.fromEnvironment(
      'ADMIN_IDS',
      defaultValue: '',
    );

    if (botToken.isEmpty) {
      throw Exception('BOT_TOKEN environment variable is required');
    }

    return BotConfig(
      botToken: botToken,
      adminIds: adminIds
          .split(',')
          .map((id) => int.tryParse(id.trim()) ?? 0)
          .where((id) => id > 0)
          .toList(),
    );
  }

  bool isAdmin(int userId) {
    return adminIds.contains(userId);
  }

  Map<String, dynamic> toMap() {
    return {
      'botToken': '***${botToken.substring(botToken.length - 4)}',
      'adminIds': adminIds,
      'waifuApiUrl': waifuApiUrl,
      'logErrors': logErrors,
      'enableStats': enableStats,
      'cleanupIntervalDays': cleanupIntervalDays,
      'maxInactivityDays': maxInactivityDays,
    };
  }

  @override
  String toString() {
    return 'BotConfig${toMap()}';
  }

  void validate() {
    if (botToken.isEmpty) {
      throw Exception('Bot token cannot be empty');
    }

    if (!botToken.contains(':')) {
      throw Exception('Invalid bot token format');
    }

    if (adminIds.isEmpty) {
      throw Exception('At least one admin ID is required');
    }

    if (adminIds.any((id) => id <= 0)) {
      throw Exception('Admin IDs must be positive integers');
    }

    if (cleanupIntervalDays <= 0) {
      throw Exception('Cleanup interval must be positive');
    }

    if (maxInactivityDays <= 0) {
      throw Exception('Max inactivity days must be positive');
    }
  }
}
