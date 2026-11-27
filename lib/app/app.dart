import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nous/features/agent/data/cron_task_store.dart';
import 'package:nous/features/telegram/telegram_service.dart';
import 'router.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';

/// Root widget for the Nous router and Astryx Material theme.
class NousApp extends ConsumerWidget {
  const NousApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    // Eagerly initialize cron task background engine & Telegram bridge on app startup
    ref.watch(cronTaskProvider);
    ref.watch(telegramServiceProvider);

    return MaterialApp.router(
      title: 'Nous',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      themeAnimationDuration: Duration.zero,
      routerConfig: router,
    );
  }
}
