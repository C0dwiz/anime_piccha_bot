import 'package:televerse/televerse.dart';
import 'package:televerse/telegram.dart';
import '../../../config/config.dart';
import '../../../models/broadcast_model.dart';
import '../../../utils/keyboard_utils.dart';
import '../../../utils/logger.dart';
import '../../../services/broadcast_service.dart';

class BroadcastHandler {
  final BotConfig _config;
  final Bot _bot;
  final BroadcastService _broadcastService;
  final Map<int, BroadcastState> _broadcastStates = {};

  BroadcastHandler(this._config, Bot bot)
    : _bot = bot,
      _broadcastService = BroadcastService(bot);

  Future<void> handleBroadcastStart(Context ctx) async {
    final cq = ctx.callbackQuery;
    if (cq == null) return;
    final userId = cq.from.id;
    if (!_config.isAdmin(userId)) {
      await ctx.answerCallbackQuery(text: '❌ Доступ запрещен');
      return;
    }

    final keyboard = KeyboardUtils.createBroadcastTypeKeyboard();
    await ctx.editMessageText(
      '📢 Режим рассылки\n\n'
      'Выберите тип рассылки:',
      replyMarkup: keyboard,
    );
  }

  Future<void> handleBroadcastType(Context ctx, String type) async {
    final cq = ctx.callbackQuery;
    if (cq == null) return;
    final adminId = cq.from.id;

    _broadcastStates[adminId] = BroadcastState(type: type, buttons: []);

    String messageText = '';
    switch (type) {
      case 'broadcast_text':
        messageText =
            '📝 Текстовая рассылка\n\n'
            'Отправьте текст сообщения:';
        break;
      case 'broadcast_photo':
        messageText =
            '🖼 Рассылка с фото\n\n'
            'Отправьте описание (будет отправлено с изображением):';
        break;
      default:
        messageText = 'Выберите тип рассылки';
    }

    final keyboard = InlineKeyboard(
      inlineKeyboard: [
        [
          InlineKeyboardButton(
            text: '« Назад',
            callbackData: 'admin_broadcast',
          ),
        ],
      ],
    );

    await ctx.editMessageText(messageText, replyMarkup: keyboard);

    Logger.info('Broadcast type selected: $type');
  }

  Future<void> handleAddButton(Context ctx) async {
    final cq = ctx.callbackQuery;
    if (cq == null) return;
    final adminId = cq.from.id;

    final state = _broadcastStates[adminId];
    if (state == null) {
      try {
        await ctx.answerCallbackQuery(text: '❌ Сессия устарела');
      } catch (e) {
        Logger.error('Error answering callback query', e);
      }
      return;
    }

    state.waitingForButtonText = true;
    try {
      await ctx.editMessageText(
        'Отправьте текст для кнопки:',
        replyMarkup: InlineKeyboard(
          inlineKeyboard: [
            [
              InlineKeyboardButton(
                text: 'Добавить URL',
                callbackData: 'broadcast_add_button',
              ),
              InlineKeyboardButton(
                text: 'Готово',
                callbackData: 'broadcast_buttons_done',
              ),
            ],
            [
              InlineKeyboardButton(
                text: '« Назад',
                callbackData: 'admin_broadcast',
              ),
            ],
          ],
        ),
      );
      Logger.info('Admin $adminId adding button');
    } catch (e) {
      final errorMsg = e.toString();
      if (errorMsg.contains('message is not modified')) {
        Logger.info('Message not modified for admin $adminId');
      } else if (errorMsg.contains('query is too old') ||
          errorMsg.contains('query ID is invalid')) {
        Logger.info('Callback query expired for admin $adminId');
      } else {
        Logger.error('Error editing message in handleAddButton', e);
      }
    }
  }

  Future<void> handleBroadcastContinue(Context ctx) async {
    final cq = ctx.callbackQuery;
    if (cq == null) return;
    final adminId = cq.from.id;

    final state = _broadcastStates[adminId];
    if (state == null) {
      await ctx.answerCallbackQuery(text: '❌ Сессия устарела');
      return;
    }

    final keyboard = InlineKeyboard(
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
        [
          InlineKeyboardButton(
            text: '« В админ-панель',
            callbackData: 'admin_back',
          ),
        ],
      ],
    );

    if (state.type == 'broadcast_photo' && state.photoUrl != null) {
      final caption =
          '📸 Предпросмотр рассылки:\n\n'
          '${state.text}\n\n'
          'Кнопок: ${state.buttons.length}';

      try {
        await ctx.api.sendPhoto(
          ChatID(adminId),
          InputFile.fromUrl(state.photoUrl!),
          caption: caption,
          replyMarkup: keyboard,
          parseMode: ParseMode.html,
        );
      } catch (e) {
        Logger.error('Failed to send photo preview', e);
        await ctx.editMessageText(
          '⚠️ Не удалось показать предпросмотр фото.\n\n'
          '${state.text}\n\n'
          'Кнопок: ${state.buttons.length}',
          replyMarkup: keyboard,
        );
      }
    } else {
      final preview = state.text == null
          ? 'Предпросмотр недоступен - текст не установлен'
          : '📢 Предпросмотр рассылки:\n\n'
                '${state.text}\n\n'
                'Кнопок: ${state.buttons.length}';

      await ctx.editMessageText(preview, replyMarkup: keyboard);
    }

    Logger.info('Admin $adminId continuing broadcast');
  }

  Future<void> handleBroadcastText(Context ctx) async {
    final message = ctx.message;
    if (message == null) return;
    final adminId = message.from?.id;
    if (adminId == null || !_config.isAdmin(adminId)) return;

    final state = _broadcastStates[adminId];
    if (state == null) return;

    final text = message.text;
    if (text == null) return;

    state.text = text;
    if (state.type == 'broadcast_photo') {
      state.waitingForPhoto = true;
      await ctx.reply(
        '✅ Описание сохранено!\n\n'
        'Теперь отправьте URL изображения или загрузите файл изображения сюда.',
        replyMarkup: KeyboardUtils.createBroadcastContinueKeyboard(),
      );
    } else {
      await ctx.reply(
        '✅ Текст сохранен!\n\n'
        'Текст: $text\n\n'
        'Что дальше?',
        replyMarkup: KeyboardUtils.createBroadcastContinueKeyboard(),
      );
    }

    Logger.info('Broadcast text saved for admin $adminId: $text');
  }

  BroadcastState? getBroadcastState(int adminId) {
    return _broadcastStates[adminId];
  }

  Future<void> handleBroadcastConfirm(Context ctx) async {
    final cq = ctx.callbackQuery;
    if (cq == null) return;
    final adminId = cq.from.id;

    final state = _broadcastStates[adminId];
    if (state == null) {
      await ctx.answerCallbackQuery(text: '❌ Сессия устарела');
      return;
    }

    await ctx.reply('🔄 Начинаю рассылку...');

    final keyboard = InlineKeyboard(
      inlineKeyboard: [
        [
          InlineKeyboardButton(
            text: '« В админ-панель',
            callbackData: 'admin_back',
          ),
        ],
      ],
    );

    try {
      final message = BroadcastMessage(
        text: state.text ?? '',
        buttons: state.buttons.isNotEmpty ? state.buttons : null,
        photoUrl: state.photoUrl,
        createdAt: DateTime.now(),
      );

      final result = await _broadcastService.sendBroadcast(message);

      await ctx.reply(
        '✅ Рассылка завершена!\n\n'
        'Тип: ${state.type}\n'
        'Кнопок: ${state.buttons.length}\n'
        'Отправлено: ${result.successful}/${result.total} (ошибок: ${result.failed})',
        replyMarkup: keyboard,
      );

      _broadcastStates.remove(adminId);
      Logger.info(
        'Broadcast completed by admin $adminId: sent ${result.successful}/${result.total}',
      );
    } catch (e) {
      await ctx.reply(
        '❌ Произошла ошибка при рассылке: $e',
        replyMarkup: keyboard,
      );
      Logger.error('Broadcast error', e);
    }
  }

  Future<void> handleButtonText(Context ctx) async {
    final message = ctx.message;
    if (message == null) return;
    final adminId = message.from?.id;
    if (adminId == null || !_config.isAdmin(adminId)) return;

    final state = _broadcastStates[adminId];
    if (state == null) return;

    final text = message.text;
    if (text == null) return;

    if (state.waitingForButtonText) {
      state.lastButtonText = text;
      state.waitingForButtonText = false;
      state.waitingForButtonUrl = true;

      await ctx.reply(
        '🔗 Текст кнопки: "$text"\n\n'
        'Отправьте URL для кнопки:',
        replyMarkup: InlineKeyboard(
          inlineKeyboard: [
            [
              InlineKeyboardButton(
                text: '✅ Готово с кнопками',
                callbackData: 'broadcast_buttons_done',
              ),
            ],
          ],
        ),
      );
      Logger.info('Admin $adminId set button text: $text');
    } else if (state.waitingForButtonUrl) {
      final buttonText = state.lastButtonText;
      if (buttonText != null) {
        state.buttons.add(BroadcastButton(text: buttonText, url: text));
        state.waitingForButtonUrl = false;
        state.lastButtonText = null;

        await ctx.reply(
          '✅ Кнопка добавлена!\n\n'
          'Кнопок в рассылке: ${state.buttons.length}\n\n'
          'Что дальше?',
          replyMarkup: KeyboardUtils.createBroadcastContinueKeyboard(),
        );
        Logger.info('Admin $adminId added button with URL: $text');
      }
    }
  }

  Future<void> handleBroadcastPhoto(Context ctx) async {
    final message = ctx.message;
    if (message == null) return;
    final adminId = message.from?.id;
    if (adminId == null || !_config.isAdmin(adminId)) return;

    final state = _broadcastStates[adminId];
    if (state == null) return;

    if (message.photo != null && message.photo!.isNotEmpty) {
      try {
        final fileId = message.photo!.last.fileId;

        final tgFile = await _bot.api.getFile(fileId);
        final filePath = tgFile.filePath;
        if (filePath != null && filePath.isNotEmpty) {
          final fileUrl =
              'https://api.telegram.org/file/bot${_config.botToken}/$filePath';
          state.photoUrl = fileUrl;
          state.waitingForPhoto = false;

          await ctx.reply(
            '✅ Изображение получено и сохранено для рассылки.',
            replyMarkup: KeyboardUtils.createBroadcastContinueKeyboard(),
          );
          Logger.info('Admin $adminId uploaded photo for broadcast: $fileUrl');
          return;
        }
      } catch (e) {
        Logger.error('Failed to retrieve uploaded photo file path', e);
      }
    }

    final text = message.text;
    if (text != null &&
        (text.startsWith('http://') || text.startsWith('https://'))) {
      state.photoUrl = text.trim();
      state.waitingForPhoto = false;
      await ctx.reply(
        '✅ URL изображения сохранён для рассылки.',
        replyMarkup: KeyboardUtils.createBroadcastContinueKeyboard(),
      );
      Logger.info(
        'Admin $adminId set photo URL for broadcast: ${state.photoUrl}',
      );
      return;
    }

    await ctx.reply(
      'Пожалуйста, отправьте корректный URL или загрузите изображение.',
    );
  }

  Future<void> handleButtonsDone(Context ctx) async {
    final cq = ctx.callbackQuery;
    if (cq == null) return;
    final adminId = cq.from.id;

    final state = _broadcastStates[adminId];
    if (state == null) {
      await ctx.answerCallbackQuery(text: '❌ Сессия устарела');
      return;
    }

    state.waitingForButtonText = false;
    state.waitingForButtonUrl = false;

    try {
      await ctx.editMessageText(
        '✅ Кнопки закончены!\n\n'
        'Всего кнопок: ${state.buttons.length}\n\n'
        'Переходим к отправке рассылки...',
        replyMarkup: InlineKeyboard(
          inlineKeyboard: [
            [
              InlineKeyboardButton(
                text: '✅ Отправить',
                callbackData: 'broadcast_confirm',
              ),
            ],
          ],
        ),
      );
      Logger.info('Admin $adminId finished adding buttons');
    } catch (e) {
      Logger.error('Error in handleButtonsDone', e);
    }
  }

  Future<void> handleBroadcastEdit(Context ctx) async {
    final cq = ctx.callbackQuery;
    if (cq == null) return;
    final adminId = cq.from.id;

    final state = _broadcastStates[adminId];
    if (state == null) {
      await ctx.answerCallbackQuery(text: '❌ Сессия устарела');
      return;
    }

    if (state.type == 'broadcast_photo') {
      final keyboard = InlineKeyboard(
        inlineKeyboard: [
          [
            InlineKeyboardButton(
              text: '✏️ Редактировать текст',
              callbackData: 'broadcast_edit_text',
            ),
            InlineKeyboardButton(
              text: '🖼️ Редактировать фото',
              callbackData: 'broadcast_edit_photo',
            ),
          ],
          [
            InlineKeyboardButton(
              text: '« Назад к предпросмотру',
              callbackData: 'broadcast_continue',
            ),
          ],
        ],
      );

      await ctx.editMessageText(
        '🛠️ Что вы хотите отредактировать?',
        replyMarkup: keyboard,
      );
    } else {
      state.waitingForEditText = true;
      await ctx.reply('✏️ Отправьте новый текст рассылки:');
    }

    Logger.info('Admin $adminId started editing broadcast');
  }

  Future<void> handleBroadcastEditText(Context ctx) async {
    final cq = ctx.callbackQuery;
    if (cq == null) return;
    final adminId = cq.from.id;

    final state = _broadcastStates[adminId];
    if (state == null) {
      await ctx.answerCallbackQuery(text: '❌ Сессия устарела');
      return;
    }

    state.waitingForEditText = true;
    await ctx.editMessageText('✏️ Отправьте новый текст рассылки:');

    Logger.info('Admin $adminId editing broadcast text');
  }

  Future<void> handleBroadcastEditPhoto(Context ctx) async {
    final cq = ctx.callbackQuery;
    if (cq == null) return;
    final adminId = cq.from.id;

    final state = _broadcastStates[adminId];
    if (state == null) {
      await ctx.answerCallbackQuery(text: '❌ Сессия устарела');
      return;
    }

    state.waitingForEditPhoto = true;
    await ctx.editMessageText(
      '🖼️ Отправьте новый URL изображения или загрузите фото:',
    );

    Logger.info('Admin $adminId editing broadcast photo');
  }

  Future<void> handleEditedText(Context ctx) async {
    final message = ctx.message;
    if (message == null) return;
    final adminId = message.from?.id;
    if (adminId == null || !_config.isAdmin(adminId)) return;

    final state = _broadcastStates[adminId];
    if (state == null) return;

    final text = message.text;
    if (text == null) return;

    state.text = text;
    state.waitingForEditText = false;

    await ctx.reply(
      '✅ Текст обновлен!\n\n'
      'Новый текст:\n$text\n\n'
      'Нажмите "Продолжить" чтобы увидеть предпросмотр.',
      replyMarkup: KeyboardUtils.createBroadcastContinueKeyboard(),
    );

    Logger.info('Admin $adminId updated broadcast text');
  }

  Future<void> handleEditedPhoto(Context ctx) async {
    final message = ctx.message;
    if (message == null) return;
    final adminId = message.from?.id;
    if (adminId == null || !_config.isAdmin(adminId)) return;

    final state = _broadcastStates[adminId];
    if (state == null) return;

    if (message.photo != null && message.photo!.isNotEmpty) {
      try {
        final fileId = message.photo!.last.fileId;
        final tgFile = await _bot.api.getFile(fileId);
        final filePath = tgFile.filePath;
        if (filePath != null && filePath.isNotEmpty) {
          final fileUrl =
              'https://api.telegram.org/file/bot${_config.botToken}/$filePath';
          state.photoUrl = fileUrl;
          state.waitingForEditPhoto = false;

          await ctx.reply(
            '✅ Фото обновлено!\n\n'
            'Нажмите "Продолжить" чтобы увидеть предпросмотр.',
            replyMarkup: KeyboardUtils.createBroadcastContinueKeyboard(),
          );
          Logger.info('Admin $adminId updated broadcast photo (uploaded)');
          return;
        }
      } catch (e) {
        Logger.error('Failed to retrieve uploaded photo file path', e);
      }
    }

    final text = message.text;
    if (text != null &&
        (text.startsWith('http://') || text.startsWith('https://'))) {
      state.photoUrl = text.trim();
      state.waitingForEditPhoto = false;

      await ctx.reply(
        '✅ URL фото обновлен!\n\n'
        'Нажмите "Продолжить" чтобы увидеть предпросмотр.',
        replyMarkup: KeyboardUtils.createBroadcastContinueKeyboard(),
      );
      Logger.info('Admin $adminId updated broadcast photo (URL)');
      return;
    }

    await ctx.reply(
      'Пожалуйста, отправьте корректный URL или загрузите изображение.',
    );
  }
}

class BroadcastState {
  final String type;
  String? text;
  List<BroadcastButton> buttons;
  bool waitingForButtonText = false;
  bool waitingForButtonUrl = false;
  bool waitingForPhoto = false;
  bool waitingForEditText = false;
  bool waitingForEditPhoto = false;
  String? lastButtonText;
  String? photoUrl;

  BroadcastState({required this.type, required this.buttons});
}
