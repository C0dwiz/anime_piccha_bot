import 'package:anime_piccha_bot/utils/keyboard_utils.dart';
import 'package:televerse/televerse.dart';
import '../../../services/storage_service.dart';
import '../../../models/user_model.dart';
import '../../../utils/logger.dart';

class StartHandler {
  static Future<void> handle(Context ctx) async {
    await _handleUserRegistration(ctx);

    await ctx.reply(
      '🎌 Привет! Я бот для отправки случайных аниме-изображений.\n\n'
      'Используй команду /pikcha чтобы получить случайное изображение!\nТакже есть веб-версия — откройте её кнопкой ниже.',
      replyMarkup: KeyboardUtils.createStartKeyboard(),
    );

    Logger.info(
      'Новый пользователь: ${ctx.message?.from?.username} (ID: ${ctx.message?.from?.id})',
    );
  }

  static Future<void> _handleUserRegistration(Context ctx) async {
    try {
      final from = ctx.message?.from;
      if (from == null) return;

      final user = StorageService.getUser(from.id);

      if (user == null) {
        final newUser = AppUser.fromTelegramUser(from);
        await StorageService.saveUser(newUser);
      } else {
        user.updateActivity();
        await StorageService.saveUser(user);
      }
    } catch (e) {
      Logger.error('Ошибка при сохранении пользователя', e);
    }
  }
}
