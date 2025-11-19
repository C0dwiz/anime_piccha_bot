import 'package:televerse/televerse.dart';
import '../../../services/storage_service.dart';
import '../../../services/waifu_api_service.dart';
import '../../../utils/logger.dart';

class PikchaHandler {
  final WaifuApiService _waifuService;

  PikchaHandler(this._waifuService);

  Future<void> handle(Context ctx) async {
    try {
      await ctx.replyWithChatAction(ChatAction.uploadPhoto);

      final imageUrl = await _waifuService.getRandomImageUrl();
      await ctx.api.sendPhoto(
        ChatID(ctx.chat?.id ?? 0),
        InputFile.fromUrl(imageUrl),
      );

      await StorageService.incrementTotalRequests();

      final userId = ctx.message?.from?.id;
      if (userId != null) {
        final user = StorageService.getUser(userId);
        if (user != null) {
          user.updateActivity();
          await StorageService.saveUser(user);
        }
      }

      Logger.info(
        'Изображение отправлено пользователю ${ctx.message?.from?.username}',
      );
    } catch (e) {
      Logger.error('Ошибка при отправке изображения', e);
      await ctx.reply(
        '❌ Произошла ошибка при загрузке изображения. Попробуйте позже.',
      );
    }
  }
}
