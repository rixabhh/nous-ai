import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme/astryx_tokens.dart';
import '../../core/storage/prefs_provider.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_logo.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _steps = [
    (
      icon: Icons.arrow_forward_rounded,
      eyebrow: 'START WITH THE OUTCOME',
      title: 'Tell Nous what you want done',
      body:
          'Write a request in your own words. Nous keeps setup separate so the first screen stays focused on your work.',
      note: 'Example: “Summarize my notes and list what needs attention.”',
    ),
    (
      icon: Icons.cloud_outlined,
      eyebrow: 'CHOOSE YOUR AI',
      title: 'Connect only what you need',
      body:
          'Use an AI service for the easiest start, or add an on-device model later. Nous will guide you when a connection is required.',
      note: 'Keys are stored in secure device storage, not inside your chats.',
    ),
    (
      icon: Icons.verified_user_outlined,
      eyebrow: 'YOU STAY IN CONTROL',
      title: 'Choose how actions are approved',
      body:
          'Nous asks before risky work by default. On a dedicated device, you can enable Full access after the one-time Android setup.',
      note:
          'You can review progress and stop active work from Home at any time.',
    ),
    (
      icon: Icons.home_outlined,
      eyebrow: 'READY WHEN YOU ARE',
      title: 'Home shows the next clear step',
      body:
          'You will see what is ready, what is optional, and what still needs setup before you start a request.',
      note:
          'Advanced controls stay in Settings and never block the common path.',
    ),
  ];

  Future<void> _finish() async {
    await ref.read(sharedPreferencesProvider).setBool('onboarding_done', true);
    if (mounted) context.go(AppRoutes.chat);
  }

  void _continue() {
    if (_page == _steps.length - 1) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: AstryxTokens.durationMedium,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const AppLogo(size: 36),
                      const SizedBox(width: AstryxTokens.space3),
                      Expanded(
                        child: Text(
                          'Nous',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      TextButton(
                        onPressed: _finish,
                        child: const Text('Skip intro'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AstryxTokens.space6),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            AstryxTokens.radiusFull,
                          ),
                          child: LinearProgressIndicator(
                            value: (_page + 1) / _steps.length,
                            minHeight: 4,
                            backgroundColor: context.astryx.interactive,
                          ),
                        ),
                      ),
                      const SizedBox(width: AstryxTokens.space3),
                      Text(
                        '${_page + 1} of ${_steps.length}',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: context.astryx.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: AstryxTokens.space8),
                  Expanded(
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: _steps.length,
                      onPageChanged: (index) => setState(() => _page = index),
                      itemBuilder: (context, index) {
                        final item = _steps[index];
                        return SingleChildScrollView(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 12, bottom: 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  item.icon,
                                  size: 32,
                                  color: context.astryx.textSecondary,
                                ),
                                const SizedBox(height: AstryxTokens.space8),
                                Text(
                                  item.eyebrow,
                                  style: Theme.of(context).textTheme.labelMedium
                                      ?.copyWith(
                                        color: context.astryx.textAccent,
                                        letterSpacing: 1,
                                      ),
                                ),
                                const SizedBox(height: AstryxTokens.space3),
                                Text(
                                  item.title,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.displaySmall,
                                ),
                                const SizedBox(height: AstryxTokens.space4),
                                Text(
                                  item.body,
                                  style: Theme.of(context).textTheme.bodyLarge
                                      ?.copyWith(
                                        color: context.astryx.textSecondary,
                                        height: 1.55,
                                      ),
                                ),
                                const SizedBox(height: AstryxTokens.space6),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: context.astryx.surface,
                                    borderRadius: BorderRadius.circular(
                                      AstryxTokens.radiusContainer,
                                    ),
                                    border: Border.all(
                                      color: context.astryx.border,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(
                                      AstryxTokens.space4,
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Icon(
                                          Icons.info_outline_rounded,
                                          size: 20,
                                          color: context.astryx.textSecondary,
                                        ),
                                        const SizedBox(
                                          width: AstryxTokens.space3,
                                        ),
                                        Expanded(
                                          child: Text(
                                            item.note,
                                            style: Theme.of(
                                              context,
                                            ).textTheme.bodyMedium,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  AppButton(
                    label: _page == _steps.length - 1
                        ? 'Go to Home'
                        : 'Continue',
                    icon: Icons.arrow_forward_rounded,
                    expanded: true,
                    onPressed: _continue,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
