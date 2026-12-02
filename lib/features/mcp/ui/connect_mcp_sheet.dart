import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mcp_dart/mcp_dart.dart' show Tool;
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/astryx_tokens.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_section.dart';
import '../../../shared/widgets/app_surface.dart';
import '../../../shared/widgets/status_pill.dart';
import '../application/mcp_controller.dart';

enum _AuthMode { none, token, oauth }

class ConnectMcpSheet extends ConsumerStatefulWidget {
  const ConnectMcpSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const ConnectMcpSheet(),
  );

  @override
  ConsumerState<ConnectMcpSheet> createState() => _ConnectMcpSheetState();
}

class _ConnectMcpSheetState extends ConsumerState<ConnectMcpSheet> {
  final _nameController = TextEditingController();
  final _urlController = TextEditingController();
  final _tokenController = TextEditingController();
  final _headerController = TextEditingController(text: 'Authorization');
  final _portalController = TextEditingController();
  var _transport = 'streamableHttp';
  var _authMode = _AuthMode.none;
  var _bearerToken = true;
  var _busy = false;
  var _connectionWorks = false;
  List<Tool> _tools = const [];

  @override
  void dispose() {
    _nameController.dispose();
    _urlController.dispose();
    _tokenController.dispose();
    _headerController.dispose();
    _portalController.dispose();
    super.dispose();
  }

  String _extractToken(String input) {
    final trimmed = input.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
      return trimmed;
    }
    Map<String, String> fragment = const {};
    try {
      if (uri.fragment.isNotEmpty) {
        fragment = Uri.splitQueryString(uri.fragment);
      }
    } on FormatException {
      fragment = const {};
    }
    for (final key in ['access_token', 'token', 'code', 'key']) {
      final value = fragment[key] ?? uri.queryParameters[key];
      if (value != null && value.isNotEmpty) return value;
    }
    return trimmed;
  }

  Map<String, String> _headers() {
    if (_authMode == _AuthMode.none) return const {};
    final token = _extractToken(_tokenController.text);
    if (token.isEmpty) return const {};
    final header = _headerController.text.trim().isEmpty
        ? 'Authorization'
        : _headerController.text.trim();
    return {
      header: _bearerToken && !token.startsWith('Bearer ')
          ? 'Bearer $token'
          : token,
    };
  }

  String? _validationError() {
    final uri = Uri.tryParse(_urlController.text.trim());
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      return 'Enter a complete connection URL.';
    }
    if (_authMode != _AuthMode.none && _tokenController.text.trim().isEmpty) {
      return 'Enter the access token for this connection.';
    }
    return null;
  }

  Future<void> _pasteToken() async {
    final clipboard = await Clipboard.getData(Clipboard.kTextPlain);
    final text = clipboard?.text?.trim();
    if (text == null || text.isEmpty) return;
    _tokenController.text = _extractToken(text);
    if (mounted) setState(() {});
  }

  Future<void> _openPortal() async {
    final uri = Uri.tryParse(_portalController.text.trim());
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a complete authorization URL.')),
      );
      return;
    }
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The authorization page could not open.')),
      );
    }
  }

  Future<void> _test() async {
    final error = _validationError();
    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    setState(() {
      _busy = true;
      _connectionWorks = false;
      _tools = const [];
    });
    try {
      final tools = await ref
          .read(mcpActionsProvider)
          .probe(_urlController.text.trim(), _transport, headers: _headers());
      if (mounted) {
        setState(() {
          _connectionWorks = true;
          _tools = tools;
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'The connection test failed. Check the URL, access token, and network.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    final error = _validationError();
    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    final url = _urlController.text.trim();
    final name = _nameController.text.trim().isEmpty
        ? Uri.parse(url).host
        : _nameController.text.trim();
    setState(() => _busy = true);
    try {
      await ref
          .read(mcpActionsProvider)
          .saveServer(
            name: name,
            url: url,
            transport: _transport,
            headers: _headers(),
          );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('The connection could not be saved. Try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: 0.92,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Add a connection',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: AstryxTokens.space1),
                      Text(
                        'Advanced setup for a compatible tool server.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: context.astryx.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: AstryxTokens.space5),
            Expanded(
              child: ListView(
                children: [
                  AppSection(
                    title: 'Server',
                    child: AppSurface(
                      child: Column(
                        children: [
                          TextField(
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Name (optional)',
                              hintText: 'Work tools',
                            ),
                          ),
                          const SizedBox(height: AstryxTokens.space4),
                          TextField(
                            controller: _urlController,
                            keyboardType: TextInputType.url,
                            autocorrect: false,
                            decoration: const InputDecoration(
                              labelText: 'Connection URL',
                              hintText: 'https://example.com/mcp',
                            ),
                          ),
                          const SizedBox(height: AstryxTokens.space4),
                          SegmentedButton<String>(
                            showSelectedIcon: false,
                            expandedInsets: EdgeInsets.zero,
                            segments: const [
                              ButtonSegment(
                                value: 'streamableHttp',
                                label: Text('HTTP'),
                              ),
                              ButtonSegment(
                                value: 'sse',
                                label: Text('Legacy SSE'),
                              ),
                            ],
                            selected: {_transport},
                            onSelectionChanged: (selection) =>
                                setState(() => _transport = selection.first),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AstryxTokens.space8),
                  AppSection(
                    title: 'Access',
                    description:
                        'Choose the method specified by the server provider.',
                    child: AppSurface(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SegmentedButton<_AuthMode>(
                            showSelectedIcon: false,
                            expandedInsets: EdgeInsets.zero,
                            segments: const [
                              ButtonSegment(
                                value: _AuthMode.none,
                                label: Text('None'),
                              ),
                              ButtonSegment(
                                value: _AuthMode.token,
                                label: Text('Token'),
                              ),
                              ButtonSegment(
                                value: _AuthMode.oauth,
                                label: Text('OAuth'),
                              ),
                            ],
                            selected: {_authMode},
                            onSelectionChanged: (selection) =>
                                setState(() => _authMode = selection.first),
                          ),
                          if (_authMode != _AuthMode.none) ...[
                            const SizedBox(height: AstryxTokens.space4),
                            if (_authMode == _AuthMode.oauth) ...[
                              TextField(
                                controller: _portalController,
                                keyboardType: TextInputType.url,
                                decoration: const InputDecoration(
                                  labelText: 'Authorization page',
                                  hintText: 'https://service.com/settings/api',
                                ),
                              ),
                              const SizedBox(height: AstryxTokens.space2),
                              AppButton(
                                label: 'Open authorization page',
                                icon: Icons.open_in_new_rounded,
                                variant: AppButtonVariant.text,
                                onPressed: _openPortal,
                              ),
                            ],
                            TextField(
                              controller: _tokenController,
                              obscureText: true,
                              autocorrect: false,
                              decoration: InputDecoration(
                                labelText: _authMode == _AuthMode.oauth
                                    ? 'Access token or callback URL'
                                    : 'Access token',
                                suffixIcon: IconButton(
                                  tooltip: 'Paste token',
                                  onPressed: _pasteToken,
                                  icon: const Icon(Icons.content_paste_rounded),
                                ),
                              ),
                            ),
                            const SizedBox(height: AstryxTokens.space4),
                            TextField(
                              controller: _headerController,
                              autocorrect: false,
                              decoration: const InputDecoration(
                                labelText: 'Header name',
                              ),
                            ),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Add Bearer prefix'),
                              value: _bearerToken,
                              onChanged: (value) =>
                                  setState(() => _bearerToken = value),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (_connectionWorks) ...[
                    const SizedBox(height: AstryxTokens.space5),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: StatusPill(
                        label: 'Connection works',
                        status: AppStatus.success,
                      ),
                    ),
                    if (_tools.isNotEmpty) ...[
                      const SizedBox(height: AstryxTokens.space3),
                      AppSurface(
                        padding: EdgeInsets.zero,
                        child: ExpansionTile(
                          title: Text(
                            '${_tools.length} tool${_tools.length == 1 ? '' : 's'} available',
                          ),
                          children: [
                            for (final tool in _tools)
                              ListTile(
                                title: Text(tool.name),
                                subtitle: tool.description == null
                                    ? null
                                    : Text(
                                        tool.description!,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
            const SizedBox(height: AstryxTokens.space4),
            AppButton(
              label: 'Save connection',
              icon: Icons.check_rounded,
              expanded: true,
              onPressed: _busy ? null : _save,
            ),
            const SizedBox(height: AstryxTokens.space2),
            AppButton(
              label: _busy ? 'Testing…' : 'Test before saving',
              variant: AppButtonVariant.text,
              expanded: true,
              onPressed: _busy ? null : _test,
            ),
          ],
        ),
      ),
    );
  }
}
