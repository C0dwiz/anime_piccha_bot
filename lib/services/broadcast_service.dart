import 'package:televerse/televerse.dart';
import 'package:televerse/telegram.dart';
import '../models/broadcast_model.dart';
import '../services/storage_service.dart';
import '../utils/logger.dart';

class BroadcastService {
  final Bot _bot;

  BroadcastService(this._bot);

  Future<BroadcastResult> sendBroadcast(BroadcastMessage message) async {
    final users = StorageService.getAllUsers();
    int successful = 0;
    int failed = 0;

    final keyboard = message.buttons != null && message.buttons!.isNotEmpty
        ? _createKeyboardFromButtons(message.buttons!)
        : null;

    for (final user in users) {
      try {
        if (message.photoUrl != null && message.photoUrl!.isNotEmpty) {
          await _bot.api.sendPhoto(
            ChatID(user.id),
            InputFile.fromUrl(message.photoUrl!),
            caption: message.text,
            replyMarkup: keyboard,
            parseMode: ParseMode.html,
          );
        } else {
          await _bot.api.sendMessage(
            ChatID(user.id),
            message.text,
            replyMarkup: keyboard,
            parseMode: ParseMode.html,
          );
        }
        successful++;
        await Future.delayed(const Duration(milliseconds: 100));
      } catch (e) {
        failed++;
        Logger.error('Ошибка при отправке пользователю ${user.id}', e);
      }
    }

    return BroadcastResult(
      successful: successful,
      failed: failed,
      total: users.length,
    );
  }

  InlineKeyboard _createKeyboardFromButtons(List<BroadcastButton> buttons) {
    final rows = <List<InlineKeyboardButton>>[];
    var currentRow = <InlineKeyboardButton>[];

    for (final button in buttons) {
      currentRow.add(InlineKeyboardButton(text: button.text, url: button.url));
      if (currentRow.length == 2) {
        rows.add(currentRow);
        currentRow = [];
      }
    }

    if (currentRow.isNotEmpty) {
      rows.add(currentRow);
    }

    return InlineKeyboard(inlineKeyboard: rows);
  }
}

class BroadcastResult {
  final int successful;
  final int failed;
  final int total;

  BroadcastResult({
    required this.successful,
    required this.failed,
    required this.total,
  });
}
