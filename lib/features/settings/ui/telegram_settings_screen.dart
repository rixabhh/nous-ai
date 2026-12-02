import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/astryx_tokens.dart';
import '../../../core/storage/prefs_provider.dart';
import '../../../core/storage/secure_keys.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_section.dart';
import '../../../shared/widgets/app_settings_page.dart';
import '../../../shared/widgets/app_surface.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../telegram/telegram_access_policy.dart';
import '../../telegram/telegram_service.dart';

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
    _tokenController.text =
        await ref.read(secureKeyStoreProvider).readTelegramToken() ?? '';
    _chatIdController.text =
        ref.read(telegramServiceProvider).allowedChatId ?? '';
  }

  @override
  void dispose() {
    _tokenController.dispose();
    _chatIdController.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    final token = _tokenController.text.trim();
    final chatId = _chatIdController.text.trim();
    final validationError = token.isEmpty
        ? 'Enter the bot token from BotFather.'
        : !isValidTelegramChatId(chatId)
        ? 'Enter the numeric chat ID that is allowed to use Nous.'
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

    if (!mounted) return;
    final connected =
        ref.read(telegramServiceProvider).status ==
        TelegramBridgeStatus.polling;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          connected
              ? 'Remote access is connected.'
              : 'Nous could not connect. Check the details and try again.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(telegramServiceProvider);
    final (status, label) = switch (state.status) {
      TelegramBridgeStatus.polling => (AppStatus.success, 'Connected'),
      TelegramBridgeStatus.error => (AppStatus.error, 'Needs attention'),
      TelegramBridgeStatus.disabled => (AppStatus.neutral, 'Off'),
    };

    return AppSettingsPage(
      title: 'Remote access',
      description:
          'Connect a private Telegram bot so one approved chat can send requests while Nous is open.',
      children: [
        AppSurface(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.botName ?? 'Telegram connection',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AstryxTokens.space1),
                    Text(
                      'Only the chat ID below is accepted. Other messages receive no response.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: context.astryx.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AstryxTokens.space3),
              StatusPill(label: label, status: status),
            ],
          ),
        ),
        const SizedBox(height: AstryxTokens.space8),
        AppSection(
          title: 'Connection details',
          child: AppSurface(
            child: Column(
              children: [
                TextField(
                  controller: _tokenController,
                  obscureText: true,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: 'Bot token',
                    hintText: 'Paste the token from BotFather',
                  ),
                ),
                const SizedBox(height: AstryxTokens.space4),
                TextField(
                  controller: _chatIdController,
                  keyboardType: const TextInputType.numberWithOptions(
                    signed: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Allowed chat ID',
                    hintText: 'A numeric user or group ID',
                    helperText: 'This is the only chat that can send requests.',
                    helperMaxLines: 2,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AstryxTokens.space4),
        AppSurface(
          color: context.astryx.interactive,
          child: Text(
            'Current limit: remote access works while the Nous app process is running. Background relay is not available yet.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: context.astryx.textSecondary,
            ),
          ),
        ),
        if (state.lastError != null) ...[
          const SizedBox(height: AstryxTokens.space4),
          AppSurface(
            color: context.astryx.errorMuted,
            child: Text(
              'Connection failed. Check the token, chat ID, and network, then try again.',
              style: TextStyle(color: context.astryx.textError),
            ),
          ),
        ],
        const SizedBox(height: AstryxTokens.space6),
        AppButton(
          label: state.status == TelegramBridgeStatus.polling
              ? 'Update connection'
              : 'Connect remote access',
          icon: Icons.send_outlined,
          expanded: true,
          onPressed: _connect,
        ),
        if (state.status != TelegramBridgeStatus.disabled) ...[
          const SizedBox(height: AstryxTokens.space3),
          AppButton(
            label: 'Turn off remote access',
            variant: AppButtonVariant.outlined,
            expanded: true,
            onPressed: () =>
                ref.read(telegramServiceProvider.notifier).stopPolling(),
          ),
        ],
      ],
    );
  }
}
