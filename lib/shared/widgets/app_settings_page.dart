import 'package:flutter/material.dart';

import '../../app/theme/astryx_tokens.dart';
import 'app_page_header.dart';

/// Consistent responsive shell for secondary settings screens.
class AppSettingsPage extends StatelessWidget {
  const AppSettingsPage({
    super.key,
    required this.title,
    required this.description,
    required this.children,
    this.actions = const [],
  });

  final String title;
  final String description;
  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 48),
              children: [
                AppPageHeader(title: title, description: description),
                const SizedBox(height: AstryxTokens.space8),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
