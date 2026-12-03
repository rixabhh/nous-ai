final RegExp _telegramChatIdPattern = RegExp(r'^-?[1-9]\d*$');

/// Invalidates in-flight polling work when the bridge stops or restarts.
class TelegramPollingGuard {
  int _generation = 0;

  int begin() => ++_generation;

  void invalidate() => _generation++;

  bool isCurrent(int generation) => generation == _generation;
}

bool isValidTelegramChatId(String? value) {
  return value != null && _telegramChatIdPattern.hasMatch(value.trim());
}

String? telegramUpdateChatId(Map<String, dynamic> update) {
  final message = update['message'];
  if (message is Map) {
    final chat = message['chat'];
    if (chat is Map) return _validId(chat['id']);
  }

  final callback = update['callback_query'];
  if (callback is! Map) return null;

  final callbackMessage = callback['message'];
  if (callbackMessage is Map) {
    final chat = callbackMessage['chat'];
    if (chat is Map) {
      final id = _validId(chat['id']);
      if (id != null) return id;
    }
  }

  final from = callback['from'];
  return from is Map ? _validId(from['id']) : null;
}

bool isTelegramUpdateAuthorized(
  Map<String, dynamic> update,
  String? allowedChatId,
) {
  if (!isValidTelegramChatId(allowedChatId)) return false;
  return telegramUpdateChatId(update) == allowedChatId!.trim();
}

String? _validId(Object? value) {
  final id = switch (value) {
    int value => value.toString(),
    String value => value.trim(),
    _ => null,
  };
  return isValidTelegramChatId(id) ? id : null;
}
