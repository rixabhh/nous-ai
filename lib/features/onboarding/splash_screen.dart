import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nous/shared/widgets/app_logo.dart';

import '../../app/router.dart';
import '../../app/theme/astryx_tokens.dart';

/// Branded splash shown briefly at launch (redirects via router).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) context.go(AppRoutes.chat);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.astryx;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: tokens.interactive,
                borderRadius: BorderRadius.circular(AstryxTokens.radiusPage),
                border: Border.all(color: tokens.border),
                boxShadow: tokens.shadowLow,
              ),
              child: Center(child: AppLogo(size: 56)),
            ),
            const SizedBox(height: 20),
            Text('Nous', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text(
              'Your work, under your control',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: tokens.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
