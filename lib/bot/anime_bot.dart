import 'package:televerse/televerse.dart';
import '../config/config.dart';
import '../services/waifu_api_service.dart';

import 'handlers/user_handlers/start_handler.dart';
import 'handlers/user_handlers/pikcha_handler.dart';
import 'handlers/admin_handlers/admin_panel_handler.dart';
import 'handlers/admin_handlers/stats_handler.dart';
import 'handlers/admin_handlers/broadcast_handler.dart';
import 'handlers/admin_handlers/broadcast_callback_handler.dart';
import 'handlers/common_handlers/message_handler.dart';

import '../utils/logger.dart';
import '../utils/keyboard_utils.dart';

class AnimeBot {
  late final Bot _bot;
  late final BotConfig _config;
  late final WaifuApiService _waifuService;
  late final KeyboardUtils keyboardUtils;

  late final PikchaHandler _pikchaHandler;
  late final AdminPanelHandler _adminPanelHandler;
  late final StatsHandler _statsHandler;
  late final BroadcastHandler _broadcastHandler;
  late final BroadcastCallbackHandler _broadcastCallbackHandler;

  AnimeBot(BotConfig config) {
    _config = config;
    _bot = Bot(config.botToken);
    _waifuService = WaifuApiService(baseUrl: config.waifuApiUrl);

    _pikchaHandler = PikchaHandler(_waifuService);
    _adminPanelHandler = AdminPanelHandler(_config);
    _statsHandler = StatsHandler(_config);
    _broadcastHandler = BroadcastHandler(_config, _bot);
    _broadcastCallbackHandler = BroadcastCallbackHandler(_broadcastHandler);
  }

  void initialize() {
    _setupCommands();
    _setupMessageHandlers();
    _setupCallbackHandlers();

    Logger.info('Bot initialized successfully');
  }

  void _setupCommands() async {
    try {
      Logger.info('Bot commands setup initialized');
    } catch (e) {
      Logger.error('Failed to set bot commands', e);
    }
  }

  void _setupMessageHandlers() {
    MessageHandler.setBroadcastHandler(_broadcastHandler);

    _bot.command('start', (ctx) {
      StartHandler.handle(ctx);
    });

    _bot.command('pikcha', (ctx) {
      _pikchaHandler.handle(ctx);
    });

    _bot.command('admin', (ctx) {
      _adminPanelHandler.handle(ctx);
    });

    _bot.onMessage((ctx) {
      MessageHandler.handle(ctx);
    });
  }

  void _setupCallbackHandlers() {
    _bot.callbackQuery('admin_stats', (ctx) {
      _statsHandler.handle(ctx);
    });

    _bot.callbackQuery('admin_broadcast', (ctx) {
      _broadcastHandler.handleBroadcastStart(ctx);
    });

    _bot.callbackQuery('admin_back', (ctx) async {
      final cq = ctx.callbackQuery;
      if (cq != null) {
        final userId = cq.from.id;
        if (!_config.isAdmin(userId)) {
          await ctx.answerCallbackQuery(text: '❌ Доступ запрещен');
          return;
        }
      }

      await ctx.editMessageText(
        '👨‍💻 Админ-панель\n\n'
        'Выберите действие:',
        replyMarkup: KeyboardUtils.createAdminKeyboard(),
      );
    });

    _bot.callbackQuery('admin_refresh', (ctx) async {
      final cq = ctx.callbackQuery;
      if (cq != null) {
        final userId = cq.from.id;
        if (!_config.isAdmin(userId)) {
          await ctx.answerCallbackQuery(text: '❌ Доступ запрещен');
          return;
        }
      }

      await ctx.answerCallbackQuery(text: '✅ Данные обновлены');
    });

    _broadcastCallbackHandler.setupCallbacks(_bot);
  }

  void start() {
    _bot.start();
    Logger.info('Bot started polling...');
  }
}
