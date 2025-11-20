import 'package:televerse/telegram.dart';
import 'package:televerse/televerse.dart' show InlineKeyboard;
import '../models/broadcast_model.dart';

class KeyboardUtils {
  static InlineKeyboard createAdminKeyboard() {
    return InlineKeyboard(
      inlineKeyboard: [
        [
          InlineKeyboardButton(
            text: '📊 Статистика',
            callbackData: 'admin_stats',
          ),
          InlineKeyboardButton(
            text: '📢 Рассылка',
            callbackData: 'admin_broadcast',
          ),
        ],
        [
          InlineKeyboardButton(
            text: '🔄 Обновить',
            callbackData: 'admin_refresh',
          ),
        ],
      ],
    );
  }

  static InlineKeyboard createStartKeyboard() {
    return InlineKeyboard(
      inlineKeyboard: [
        [
          InlineKeyboardButton(
            text: '📊 Статистика',
            webApp: WebAppInfo(url: "localhost:3030"),
          ),
        ],
      ],
    );
  }

  static InlineKeyboard createBroadcastTypeKeyboard() {
    return InlineKeyboard(
      inlineKeyboard: [
        [
          InlineKeyboardButton(
            text: '📝 Текст',
            callbackData: 'broadcast_text',
          ),
          InlineKeyboardButton(
            text: '🖼 Текст + фото',
            callbackData: 'broadcast_photo',
          ),
        ],
        [InlineKeyboardButton(text: '« Назад', callbackData: 'admin_back')],
      ],
    );
  }

  static InlineKeyboard createBroadcastConfirmationKeyboard() {
    return InlineKeyboard(
      inlineKeyboard: [
        [
          InlineKeyboardButton(
            text: '✅ Отправить',
            callbackData: 'broadcast_confirm',
          ),
          InlineKeyboardButton(
            text: '✏️ Редактировать',
            callbackData: 'broadcast_edit',
          ),
        ],
        [InlineKeyboardButton(text: '« Отмена', callbackData: 'admin_back')],
      ],
    );
  }

  static InlineKeyboard createBroadcastButtonsKeyboard(
    List<BroadcastButton> buttons,
  ) {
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

    rows.add([
      InlineKeyboardButton(text: '« Назад', callbackData: 'admin_broadcast'),
    ]);

    return InlineKeyboard(inlineKeyboard: rows);
  }

  static InlineKeyboard createBroadcastContinueKeyboard() {
    return InlineKeyboard(
      inlineKeyboard: [
        [
          InlineKeyboardButton(
            text: '➕ Добавить кнопку',
            callbackData: 'broadcast_add_button',
          ),
        ],
        [
          InlineKeyboardButton(
            text: '✅ Готово',
            callbackData: 'broadcast_continue',
          ),
          InlineKeyboardButton(
            text: '« Назад',
            callbackData: 'admin_broadcast',
          ),
        ],
      ],
    );
  }
}
