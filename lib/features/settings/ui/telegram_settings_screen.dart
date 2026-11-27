import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nous/app/theme/astryx_tokens.dart';
import 'package:nous/core/storage/prefs_provider.dart';
import 'package:nous/core/storage/secure_keys.dart';
import 'package:nous/shared/widgets/app_icons.dart';
import 'package:nous/shared/widgets/app_button.dart';
import 'package:nous/shared/widgets/status_dot.dart';
import 'package:nous/features/telegram/telegram_access_policy.dart';
import 'package:nous/features/telegram/telegram_service.dart';

class TelegramSettingsScreen extends ConsumerStatefulWidget {
  const TelegramSettingsScreen({super.key});

  @override
  ConsumerState<TelegramSettingsScreen> createState() =>
      _TelegramSettingsScreenState();
}

class _TelegramSettingsScreenState
    extends ConsumerState<TelegramSettingsScreen> {
  final _tokenController = TextEditingController();
  final _chatIdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final token = await ref.read(secureKeyStoreProvider).readTelegramToken();
    final state = ref.read(telegramServiceProvider);
    _tokenController.text = token ?? '';
    _chatIdController.text = state.allowedChatId ?? '';
  }

  @override
  void dispose() {
    _tokenController.dispose();
    _chatIdController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final token = _tokenController.text.trim();
    final chatId = _chatIdController.text.trim();

    final validationError = token.isEmpty
        ? 'Enter a Telegram bot token.'
        : !isValidTelegramChatId(chatId)
        ? 'Enter a valid numeric user or group chat ID.'
        : null;
    if (validationError != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(validationError)));
      return;
    }

    await ref.read(secureKeyStoreProvider).writeTelegramToken(token);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString('telegram_allowed_chat_id', chatId);
    await prefs.setBool('telegram_bridge_enabled', true);

    await ref.read(telegramServiceProvider.notifier).startPolling();

    if (mounted) {
      final connected =
          ref.read(telegramServiceProvider).status ==
          TelegramBridgeStatus.polling;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            connected
                ? 'Telegram bridge connected.'
                : 'Telegram bridge could not connect.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.astryx;
    final state = ref.watch(telegramServiceProvider);

    final statusDotState = switch (state.status) {
      TelegramBridgeStatus.polling => StatusDotState.connected,
      TelegramBridgeStatus.error => StatusDotState.error,
      TelegramBridgeStatus.disabled => StatusDotState.idle,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Telegram Bridge',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Info banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: tokens.interactive,
              borderRadius: BorderRadius.circular(AstryxTokens.radiusElement),
              border: Border.all(color: tokens.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusDot(state: statusDotState),
                    const SizedBox(width: 8),
                    Text(
                      'Status: ${state.status.name.toUpperCase()}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Connect a Telegram Bot token to query Nous remotely. '
                  'Only messages from your allowed Chat ID will be processed.',
                  style: TextStyle(color: tokens.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Bot Token Input
          TextField(
            controller: _tokenController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Bot Token (from @BotFather)',
              hintText: '123456789:ABCdefGhIJKlmNoPQRsTUVwxyZ',
              filled: true,
              fillColor: tokens.interactive,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AstryxTokens.radiusElement),
                borderSide: BorderSide(color: tokens.border),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Allowed Chat ID Input
          TextField(
            controller: _chatIdController,
            keyboardType: const TextInputType.numberWithOptions(signed: true),
            decoration: InputDecoration(
              labelText: 'Allowed Chat ID (required)',
              hintText: 'User: 987654321  Group: -1001234567890',
              helperText:
                  'Only this numeric user or group ID can send commands.',
              helperMaxLines: 2,
              filled: true,
              fillColor: tokens.interactive,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AstryxTokens.radiusElement),
                borderSide: BorderSide(color: tokens.border),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Current foreground bridge behavior
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: tokens.interactive.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(AstryxTokens.radiusElement),
              border: Border.all(
                color: tokens.border.withValues(alpha: 0.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(AppIcons.cpu, size: 14, color: tokens.accent),
                    const SizedBox(width: 6),
                    Text(
                      'SECURITY & CURRENT LIMIT',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.7,
                        color: tokens.accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '• Configure the numeric ID before starting; unauthorized updates receive no reply.\n'
                  '• Use /ping after connecting, then send prompts from that chat only.\n'
                  '• This Phase 1 bridge polls while the Nous UI process is running. Native background relay arrives in Phase 4.',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.45,
                    color: tokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          if (state.lastError != null) ...[
            Text(
              'Error: ${state.lastError}',
              style: const TextStyle(color: Colors.redAccent),
            ),
            const SizedBox(height: 14),
          ],

          Row(
            children: [
              if (state.status != TelegramBridgeStatus.disabled)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => ref
                        .read(telegramServiceProvider.notifier)
                        .stopPolling(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(color: tokens.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AstryxTokens.radiusElement),
                      ),
                    ),
                    child: const Text('Disconnect'),
                  ),
                ),
              if (state.status != TelegramBridgeStatus.disabled)
                const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  label: 'Save & Start Bridge',
                  icon: AppIcons.send,
                  onPressed: _save,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
