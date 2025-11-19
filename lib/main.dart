import 'dart:io';

import 'config/config.dart';
import 'services/sqlite_service.dart';
import 'bot/anime_bot.dart';
import 'utils/logger.dart';

void main() async {
  try {
    Logger.info('Starting Anime Telegram Bot...');

    final config = BotConfig.fromYaml('config.yaml');
    Logger.info('Configuration loaded successfully');

    await SqliteService.init();
    Logger.info('SQLite database initialized');

    final bot = AnimeBot(config);
    bot.initialize();
    bot.start();

    Logger.info('Bot is now running!');
  } catch (e) {
    Logger.error('Failed to start bot', e);
    exit(1);
  }
}
