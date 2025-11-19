import 'package:televerse/televerse.dart';
import '../../../config/config.dart';
import '../../../utils/keyboard_utils.dart';

class AdminPanelHandler {
  final BotConfig _config;

  AdminPanelHandler(this._config);

  Future<void> handle(Context ctx) async {
    final from = ctx.message?.from;
    if (from == null || !_config.isAdmin(from.id)) {
      await ctx.reply('❌ У вас нет прав доступа к админ-панели.');
      return;
    }

    final keyboard = KeyboardUtils.createAdminKeyboard();

    await ctx.reply(
      '👨‍💻 Админ-панель\n\n'
      'Выберите действие:',
      replyMarkup: keyboard,
    );
  }
}
