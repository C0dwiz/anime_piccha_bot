import 'package:televerse/televerse.dart';
import '../../../services/storage_service.dart';
import '../../../models/user_model.dart';
import '../../../utils/logger.dart';
import '../admin_handlers/broadcast_handler.dart';

class MessageHandler {
  static BroadcastHandler? _broadcastHandler;

  static void setBroadcastHandler(BroadcastHandler handler) {
    _broadcastHandler = handler;
  }

  static Future<void> handle(Context ctx) async {
    await _handleUserRegistration(ctx);
  }

  static Future<void> _handleUserRegistration(Context ctx) async {
    try {
      final from = ctx.message?.from;
      if (from == null) return;

      if (_broadcastHandler != null) {
        final broadcastState = _broadcastHandler!.getBroadcastState(from.id);
        if (broadcastState != null) {
          if (broadcastState.waitingForPhoto &&
              (ctx.message?.photo != null ||
                  (ctx.message?.text != null &&
                      (ctx.message!.text!.startsWith('http://') ||
                          ctx.message!.text!.startsWith('https://'))))) {
            await _broadcastHandler!.handleBroadcastPhoto(ctx);
            return;
          }

          // If admin is editing text
          if (broadcastState.waitingForEditText && ctx.message?.text != null) {
            await _broadcastHandler!.handleEditedText(ctx);
            return;
          }

          // If admin is editing photo (URL or upload)
          if (broadcastState.waitingForEditPhoto &&
              (ctx.message?.photo != null || ctx.message?.text != null)) {
            await _broadcastHandler!.handleEditedPhoto(ctx);
            return;
          }

          if (broadcastState.text == null &&
              !broadcastState.waitingForButtonText &&
              !broadcastState.waitingForButtonUrl &&
              ctx.message?.text != null) {
            await _broadcastHandler!.handleBroadcastText(ctx);
            return;
          }

          if ((broadcastState.waitingForButtonText ||
                  broadcastState.waitingForButtonUrl) &&
              ctx.message?.text != null) {
            await _broadcastHandler!.handleButtonText(ctx);
            return;
          }
        }
      }

      final user = StorageService.getUser(from.id);

      if (user == null) {
        final newUser = AppUser.fromTelegramUser(from);
        await StorageService.saveUser(newUser);
        Logger.info('Новый пользователь: ${from.username} (ID: ${from.id})');
      } else {
        user.updateActivity();
        await StorageService.saveUser(user);
      }
    } catch (e) {
      Logger.error('Ошибка при сохранении пользователя', e);
    }
  }
}
