import 'package:anime_piccha_bot/anime_piccha_bot.dart';
import 'dart:io';
import 'package:yaml/yaml.dart';

void main(List<String> arguments) async {
  final configFile = File('config.yaml');
  if (!configFile.existsSync()) {
    print('Error: config.yaml not found');
    return;
  }

  final configContent = configFile.readAsStringSync();
  final configYaml = loadYaml(configContent);

  final config = BotConfig(
    botToken: configYaml['bot_token'] ?? '',
    waifuApiUrl:
        configYaml['waifu_api_url'] ?? 'https://api.waifu.pics/sfw/waifu',
    adminIds: List<int>.from(configYaml['admin_ids'] ?? []),
  );

  // Инициализируем хранилище перед запуском бота
  await StorageService.init();

  final bot = AnimeBot(config);
  bot.initialize();
  bot.start();
}
