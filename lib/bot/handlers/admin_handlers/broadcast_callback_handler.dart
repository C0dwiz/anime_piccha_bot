import 'package:televerse/televerse.dart';
import 'broadcast_handler.dart';

class BroadcastCallbackHandler {
  final BroadcastHandler _broadcastHandler;

  BroadcastCallbackHandler(this._broadcastHandler);

  void setupCallbacks(Bot bot) {
    bot.callbackQuery('broadcast_text', (ctx) async {
      await _broadcastHandler.handleBroadcastType(ctx, 'broadcast_text');
    });

    bot.callbackQuery('broadcast_photo', (ctx) async {
      await _broadcastHandler.handleBroadcastType(ctx, 'broadcast_photo');
    });

    bot.callbackQuery('broadcast_add_button', (ctx) async {
      await _broadcastHandler.handleAddButton(ctx);
    });

    bot.callbackQuery('broadcast_continue', (ctx) async {
      await _broadcastHandler.handleBroadcastContinue(ctx);
    });

    bot.callbackQuery('broadcast_confirm', (ctx) async {
      await _broadcastHandler.handleBroadcastConfirm(ctx);
    });

    bot.callbackQuery('broadcast_edit', (ctx) async {
      await _broadcastHandler.handleBroadcastEdit(ctx);
    });

    bot.callbackQuery('broadcast_edit_text', (ctx) async {
      await _broadcastHandler.handleBroadcastEditText(ctx);
    });

    bot.callbackQuery('broadcast_edit_photo', (ctx) async {
      await _broadcastHandler.handleBroadcastEditPhoto(ctx);
    });

    bot.callbackQuery('broadcast_buttons_done', (ctx) async {
      await _broadcastHandler.handleButtonsDone(ctx);
    });
  }
}
