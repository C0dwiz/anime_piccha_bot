import 'package:televerse/televerse.dart';
import 'package:televerse/telegram.dart';
import '../../../config/config.dart';
import '../../../services/storage_service.dart';

class StatsHandler {
  final BotConfig _config;

  StatsHandler(this._config);

  Future<void> handle(Context ctx) async {
    final cq = ctx.callbackQuery;
    if (cq == null) return;
    final userId = cq.from.id;
    if (!_config.isAdmin(userId)) {
      await ctx.answerCallbackQuery(text: '❌ Доступ запрещен');
      return;
    }

    final totalUsers = StorageService.getTotalUsers();
    final totalRequests = StorageService.getTotalRequests();
    final users = StorageService.getAllUsers();

    final activeUsers = users
        .where(
          (user) => user.lastActive.isAfter(
            DateTime.now().subtract(const Duration(days: 7)),
          ),
        )
        .length;

    final keyboard = InlineKeyboard(
      inlineKeyboard: [
        [
          InlineKeyboardButton(text: '« Назад', callbackData: 'admin_back'),
          InlineKeyboardButton(
            text: '🔄 Обновить',
            callbackData: 'admin_stats',
          ),
        ],
      ],
    );

    try {
      await ctx.editMessageText(
        '📊 Статистика бота:\n\n'
        '👥 Всего пользователей: $totalUsers\n'
        '🔥 Активных за неделю: $activeUsers\n'
        '📨 Всего запросов: $totalRequests\n'
        '📅 Последнее обновление: ${DateTime.now().toString().substring(0, 16)}',
        replyMarkup: keyboard,
      );
    } catch (e) {
      // Ignore "message is not modified" errors when refresh button is clicked
      if (!e.toString().contains('not modified')) {
        rethrow;
      }
    }
  }
}
