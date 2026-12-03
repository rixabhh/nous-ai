import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nous/core/db/app_database.dart';
import 'package:nous/core/storage/prefs_provider.dart';
import 'package:nous/core/storage/secure_keys.dart';
import 'package:nous/features/conversations/application/conversations_controller.dart';
import 'package:nous/features/chat/application/chat_controller.dart';
import 'package:nous/features/providers/application/providers_controller.dart';
import 'package:nous/features/telegram/telegram_access_policy.dart';

enum TelegramBridgeStatus { disabled, polling, error }

class TelegramServiceState {
  const TelegramServiceState({
    this.status = TelegramBridgeStatus.disabled,
    this.botName,
    this.allowedChatId,
    this.lastError,
  });

  final TelegramBridgeStatus status;
  final String? botName;
  final String? allowedChatId;
  final String? lastError;

  TelegramServiceState copyWith({
    TelegramBridgeStatus? status,
    String? botName,
    String? allowedChatId,
    String? lastError,
    bool clearLastError = false,
  }) => TelegramServiceState(
    status: status ?? this.status,
    botName: botName ?? this.botName,
    allowedChatId: allowedChatId ?? this.allowedChatId,
    lastError: clearLastError ? null : (lastError ?? this.lastError),
  );
}

final telegramServiceProvider =
    NotifierProvider<TelegramServiceNotifier, TelegramServiceState>(
      TelegramServiceNotifier.new,
    );

class TelegramServiceNotifier extends Notifier<TelegramServiceState> {
  Timer? _pollingTimer;
  int _lastUpdateId = 0;
  bool _isPolling = false;
  int? _activeTelegramGeneration;
  final _pollingGuard = TelegramPollingGuard();
  final _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );

  @override
  TelegramServiceState build() {
    ref.onDispose(() {
      _pollingGuard.invalidate();
      _pollingTimer?.cancel();
      _pollingTimer = null;
    });

    final prefs = ref.watch(sharedPreferencesProvider);
    final enabled = prefs.getBool('telegram_bridge_enabled') ?? false;
    final chatId = prefs.getString('telegram_allowed_chat_id')?.trim();

    if (enabled && isValidTelegramChatId(chatId)) {
      Future.microtask(() => startPolling());
    }
    return TelegramServiceState(
      status: enabled && !isValidTelegramChatId(chatId)
          ? TelegramBridgeStatus.error
          : TelegramBridgeStatus.disabled,
      allowedChatId: chatId,
      lastError: enabled && !isValidTelegramChatId(chatId)
          ? 'A valid numeric Telegram chat ID is required.'
          : null,
    );
  }

  Future<void> startPolling() async {
    final generation = _pollingGuard.begin();
    _cancelActiveTelegramGeneration();
    final prefs = ref.read(sharedPreferencesProvider);
    final chatId = prefs.getString('telegram_allowed_chat_id')?.trim();
    _pollingTimer?.cancel();
    _pollingTimer = null;

    if (!isValidTelegramChatId(chatId)) {
      state = state.copyWith(
        status: TelegramBridgeStatus.error,
        lastError: 'A valid numeric Telegram chat ID is required.',
      );
      return;
    }

    final token = await ref.read(secureKeyStoreProvider).readTelegramToken();
    if (!_pollingGuard.isCurrent(generation)) return;
    if (token == null || token.trim().isEmpty) {
      state = state.copyWith(
        status: TelegramBridgeStatus.error,
        lastError: 'Bot token not found in secure storage.',
      );
      return;
    }

    try {
      // Validate token & query bot info
      final me = await _dio.get('https://api.telegram.org/bot$token/getMe');
      if (!_pollingGuard.isCurrent(generation)) return;
      final botUser = me.data?['result']?['username'] as String?;

      state = state.copyWith(
        status: TelegramBridgeStatus.polling,
        botName: botUser != null ? '@$botUser' : 'Nous Bot',
        allowedChatId: chatId,
        clearLastError: true,
      );

      // On startup, query the latest update_id so old stale updates are acknowledged
      if (_lastUpdateId == 0) {
        try {
          final initRes = await _dio.get(
            'https://api.telegram.org/bot$token/getUpdates',
            queryParameters: {'offset': -1, 'timeout': 0},
          );
          if (!_pollingGuard.isCurrent(generation)) return;
          final initUpdates = initRes.data?['result'] as List? ?? [];
          if (initUpdates.isNotEmpty) {
            final last = initUpdates.last as Map<String, dynamic>;
            _lastUpdateId = (last['update_id'] as int? ?? 0);
          }
        } catch (_) {}
      }

      _pollingTimer?.cancel();
      _pollingTimer = Timer.periodic(
        const Duration(seconds: 3),
        (_) => _pollUpdates(token, chatId!, generation),
      );
    } catch (_) {
      if (!_pollingGuard.isCurrent(generation)) return;
      state = state.copyWith(
        status: TelegramBridgeStatus.error,
        lastError:
            'Telegram connection failed. Check the bot token and network.',
      );
    }
  }

  void stopPolling() {
    _pollingGuard.invalidate();
    _pollingTimer?.cancel();
    _pollingTimer = null;
    _cancelActiveTelegramGeneration();
    unawaited(
      ref
          .read(sharedPreferencesProvider)
          .setBool('telegram_bridge_enabled', false),
    );
    state = state.copyWith(
      status: TelegramBridgeStatus.disabled,
      clearLastError: true,
    );
  }

  void _cancelActiveTelegramGeneration() {
    if (_activeTelegramGeneration == null) return;
    ref.read(chatControllerProvider.notifier).stopGeneration();
    _activeTelegramGeneration = null;
  }

  Future<void> _pollUpdates(
    String token,
    String allowedChatId,
    int generation,
  ) async {
    if (!_pollingGuard.isCurrent(generation)) return;
    if (_isPolling) return;
    _isPolling = true;

    try {
      final res = await _dio.get(
        'https://api.telegram.org/bot$token/getUpdates',
        queryParameters: {'offset': _lastUpdateId + 1, 'timeout': 5},
      );
      if (!_pollingGuard.isCurrent(generation)) return;

      final updates = res.data?['result'] as List? ?? [];
      for (final update in updates) {
        if (!_pollingGuard.isCurrent(generation)) return;
        if (update is! Map<String, dynamic>) continue;
        final updateId = update['update_id'];
        if (updateId is! int) continue;
        if (updateId > _lastUpdateId) _lastUpdateId = updateId;

        final isMessage = update['message'] is Map;
        final isCallback = update['callback_query'] is Map;
        if (!isMessage && !isCallback) continue;
        if (!isTelegramUpdateAuthorized(update, allowedChatId)) continue;

        // Callback handling arrives with the native Phase 4 relay. The
        // authorization check above remains mandatory before any processing.
        final message = update['message'];
        if (message is! Map<String, dynamic>) continue;

        final text = message['text'] as String? ?? '';
        final chatId = telegramUpdateChatId(update)!;
        final fromUser = message['from']?['first_name'] as String? ?? 'User';

        if (text.isNotEmpty) {
          await _handleTelegramMessage(
            token,
            chatId,
            fromUser,
            text,
            generation,
          );
        }
      }
    } catch (_) {
      // Keep polling silently on network glitches
    } finally {
      _isPolling = false;
    }
  }

  Future<void> _handleTelegramMessage(
    String token,
    String chatId,
    String fromUser,
    String text,
    int generation,
  ) async {
    bool isActive() => _pollingGuard.isCurrent(generation);

    if (!isActive()) return;
    final trimmed = text.trim();

    // 1. Built-in command handlers
    if (trimmed == '/start' || trimmed == '/help') {
      await _sendTelegramMessage(
        token,
        chatId,
        '👋 **Hello $fromUser! Welcome to Nous AI.**\n\n'
        'This chat is authorized to send prompts while the Nous app process is running.\n\n'
        '📌 **Your Chat ID:** `$chatId`\n'
        '🤖 **Bot Status:** Online & Connected\n\n'
        'Send a prompt, task, or question to use your configured provider.',
        generation: generation,
      );
      return;
    }

    if (trimmed == '/id') {
      await _sendTelegramMessage(
        token,
        chatId,
        '🆔 **Your Telegram Chat ID:** `$chatId`',
        generation: generation,
      );
      return;
    }

    if (trimmed == '/ping') {
      await _sendTelegramMessage(
        token,
        chatId,
        '🏓 **Pong!** Nous Mobile Agent is online and connected.',
        generation: generation,
      );
      return;
    }

    // 2. Check if an AI provider exists
    final activeConfig = await ref.read(activeProviderConfigProvider.future);
    if (!isActive()) return;
    final demoMode = ref.read(chatControllerProvider).demoMode;

    if (activeConfig == null && !demoMode) {
      await _sendTelegramMessage(
        token,
        chatId,
        '⚠️ **Nous Error**: No AI Provider configured in the mobile app.\n\n'
        'Please open Nous on your phone and add an AI provider key (OpenAI, Claude, Gemini, Groq, or Ollama) in **Settings > AI Providers**.',
        generation: generation,
      );
      return;
    }

    // 3. Resolve or create a persistent Telegram conversation for this chat ID
    final db = ref.read(appDatabaseProvider);
    final allConversations = await db.conversationsDao.getAll();
    if (!isActive()) return;
    final telegramConv = allConversations
        .where((c) => c.source == 'telegram_$chatId' || c.source == 'telegram')
        .firstOrNull;

    String convId;
    if (telegramConv != null) {
      convId = telegramConv.id;
      await db.conversationsDao.rename(convId, 'Telegram: ${trimmed.take(24)}');
      if (!isActive()) return;
    } else {
      final conversationActions = ref.read(conversationActionsProvider);
      convId = await conversationActions.createConversation(
        source: 'telegram_$chatId',
      );
      if (!isActive()) return;
      await db.conversationsDao.rename(convId, 'Telegram: ${trimmed.take(24)}');
      if (!isActive()) return;
    }

    // Set active conversation ID
    ref.read(currentConversationIdProvider.notifier).state = convId;

    // 4. Send typing indicator to Telegram
    await _sendChatAction(token, chatId, 'typing', generation);
    if (!isActive()) return;

    try {
      // Execute message generation via ChatController
      _activeTelegramGeneration = generation;
      await ref
          .read(chatControllerProvider.notifier)
          .sendMessage(text: trimmed, isRequestActive: isActive);
      if (!isActive()) return;

      // Check for controller error
      final chatState = ref.read(chatControllerProvider);
      if (chatState.error != null && chatState.error!.isNotEmpty) {
        await _sendTelegramMessage(
          token,
          chatId,
          '⚠️ **AI Generation Error**:\n${chatState.error}',
          generation: generation,
        );
        if (!isActive()) return;
        ref.read(chatControllerProvider.notifier).clearError();
        return;
      }

      // Fetch the generated assistant message
      final messages = await db.messagesDao.getForConversation(convId);
      if (!isActive()) return;
      final lastAssistantMsg = messages
          .where((m) => m.role == 'assistant')
          .lastOrNull;

      if (lastAssistantMsg != null &&
          lastAssistantMsg.content.trim().isNotEmpty) {
        await _sendTelegramMessage(
          token,
          chatId,
          lastAssistantMsg.content.trim(),
          generation: generation,
        );
      } else {
        await _sendTelegramMessage(
          token,
          chatId,
          '⚡ Nous processed your request.',
          generation: generation,
        );
      }
    } catch (_) {
      if (isActive()) {
        await _sendTelegramMessage(
          token,
          chatId,
          '❌ **Request failed inside Nous.** Check the app for details.',
          generation: generation,
        );
      }
    } finally {
      if (_activeTelegramGeneration == generation) {
        _activeTelegramGeneration = null;
      }
    }
  }

  /// Sends a chat action like 'typing'
  Future<void> _sendChatAction(
    String token,
    String chatId,
    String action,
    int generation,
  ) async {
    if (!_pollingGuard.isCurrent(generation)) return;
    try {
      await _dio.post(
        'https://api.telegram.org/bot$token/sendChatAction',
        data: {'chat_id': chatId, 'action': action},
      );
    } catch (_) {}
  }

  /// Sends text message to Telegram with auto-chunking for messages > 4000 chars.
  Future<void> _sendTelegramMessage(
    String token,
    String chatId,
    String text, {
    int? generation,
  }) async {
    bool isActive() =>
        generation == null || _pollingGuard.isCurrent(generation);

    if (!isActive()) return;
    const maxChunk = 4000;
    try {
      if (text.length <= maxChunk) {
        await _dio.post(
          'https://api.telegram.org/bot$token/sendMessage',
          data: {'chat_id': chatId, 'text': text},
        );
        return;
      }

      // Chunk long messages
      for (var i = 0; i < text.length; i += maxChunk) {
        if (!isActive()) return;
        final end = (i + maxChunk < text.length) ? i + maxChunk : text.length;
        final chunk = text.substring(i, end);
        await _dio.post(
          'https://api.telegram.org/bot$token/sendMessage',
          data: {'chat_id': chatId, 'text': chunk},
        );
        await Future.delayed(const Duration(milliseconds: 150));
      }
    } catch (_) {
      if (!isActive()) return;
      // Fallback in case of formatting error
      try {
        await _dio.post(
          'https://api.telegram.org/bot$token/sendMessage',
          data: {'chat_id': chatId, 'text': text.take(4000)},
        );
      } catch (_) {}
    }
  }

  /// Sends a configured notification or reminder alert to Telegram.
  Future<void> postNotification(String text) async {
    final chatId = state.allowedChatId;
    if (!isValidTelegramChatId(chatId)) {
      return;
    }
    final token = await ref.read(secureKeyStoreProvider).readTelegramToken();
    if (token == null || token.trim().isEmpty) return;
    await _sendTelegramMessage(token, chatId!, text);
  }
}

extension StringTakeX on String {
  String take(int n) => length <= n ? this : '${substring(0, n)}…';
}
