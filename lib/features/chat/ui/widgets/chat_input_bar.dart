import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../../app/theme/astryx_tokens.dart';
import '../../../../core/models/chat_models.dart';
import '../../../../shared/widgets/app_icons.dart';
import '../../../local_models/data/local_model_info.dart';
import '../../../local_models/data/local_model_store.dart';
import '../../application/chat_controller.dart';

/// Command input with attachments and explicit send/stop actions.
class ChatInputBar extends ConsumerStatefulWidget {
  const ChatInputBar({super.key, required this.enabled});

  final bool enabled;

  @override
  ConsumerState<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends ConsumerState<ChatInputBar> {
  final _textController = TextEditingController();
  final _focusNode = FocusNode();
  final List<AttachmentMeta> _attachments = [];

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _pickFiles() async {
    final result = await FilePicker.pickFiles();
    if (result.isEmpty) return;
    setState(() {
      for (final file in result) {
        if (file.path == null) continue;
        final extension = p.extension(file.name).replaceFirst('.', '');
        int? size;
        try {
          size = File(file.path!).lengthSync();
        } catch (_) {}
        _attachments.add(
          AttachmentMeta(
            name: file.name,
            path: file.path!,
            mimeType: _guessMime(extension),
            sizeBytes: size,
          ),
        );
      }
    });
  }

  static String _guessMime(String? extension) =>
      switch (extension?.toLowerCase()) {
        'png' ||
        'jpg' ||
        'jpeg' ||
        'gif' ||
        'webp' => 'image/${extension ?? 'png'}',
        'pdf' => 'application/pdf',
        'md' => 'text/markdown',
        'dart' ||
        'js' ||
        'py' ||
        'java' ||
        'kt' ||
        'swift' ||
        'txt' => 'text/plain',
        _ => 'application/octet-stream',
      };

  void _send() {
    final chatState = ref.read(chatControllerProvider);
    final activeModel = ref.read(localModelStoreProvider).activeModel;
    final isLocalImage =
        chatState.localMode && activeModel?.type == LocalModelType.imageModel;
    var text = _textController.text.trim();
    if (text.isEmpty && _attachments.isEmpty) return;

    if (isLocalImage && !_isImageRequest(text)) text = '/image $text';
    HapticFeedback.lightImpact();
    ref
        .read(chatControllerProvider.notifier)
        .sendMessage(text: text, attachments: List.unmodifiable(_attachments));
    _textController.clear();
    setState(_attachments.clear);
    _focusNode.requestFocus();
  }

  bool _isImageRequest(String text) {
    final lower = text.toLowerCase();
    return lower.startsWith('/image') ||
        lower.startsWith('/img') ||
        lower.startsWith('generate image') ||
        lower.startsWith('create image') ||
        lower.startsWith('draw ') ||
        lower.startsWith('paint ');
  }

  Future<void> _showImageOptions() {
    final model = ref.read(localModelStoreProvider).activeModel;
    if (model == null) return Future.value();
    return showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20 + MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Image options',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AstryxTokens.space1),
            Text(
              'Adjust only when the default result needs more control.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: context.astryx.textSecondary,
              ),
            ),
            const SizedBox(height: AstryxTokens.space5),
            DropdownButtonFormField<int>(
              initialValue: model.steps,
              decoration: const InputDecoration(labelText: 'Quality steps'),
              items: const [10, 20, 30, 50]
                  .map(
                    (value) => DropdownMenuItem(
                      value: value,
                      child: Text('$value steps'),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  ref
                      .read(localModelStoreProvider.notifier)
                      .updateActiveOrPresetImageParams(steps: value);
                }
              },
            ),
            const SizedBox(height: AstryxTokens.space4),
            DropdownButtonFormField<String>(
              initialValue: model.aspectRatio,
              decoration: const InputDecoration(labelText: 'Frame'),
              items: const ['1:1', '16:9', '9:16', '4:3', '3:4']
                  .map(
                    (value) =>
                        DropdownMenuItem(value: value, child: Text(value)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  ref
                      .read(localModelStoreProvider.notifier)
                      .updateActiveOrPresetImageParams(aspectRatio: value);
                }
              },
            ),
            const SizedBox(height: AstryxTokens.space4),
            DropdownButtonFormField<String>(
              initialValue: model.sampler,
              decoration: const InputDecoration(labelText: 'Rendering method'),
              items: const ['Euler A', 'DPM++ 2M', 'DDIM']
                  .map(
                    (value) =>
                        DropdownMenuItem(value: value, child: Text(value)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  ref
                      .read(localModelStoreProvider.notifier)
                      .updateActiveOrPresetImageParams(sampler: value);
                }
              },
            ),
            const SizedBox(height: AstryxTokens.space5),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: () => Navigator.of(sheetContext).pop(),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.astryx;
    final chatState = ref.watch(chatControllerProvider);
    final activeModel = ref.watch(localModelStoreProvider).activeModel;
    final isLocalImage =
        chatState.localMode && activeModel?.type == LocalModelType.imageModel;
    final generating = chatState.isGenerating;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: tokens.interactive,
                borderRadius: BorderRadius.circular(
                  AstryxTokens.radiusContainer,
                ),
                border: Border.all(color: tokens.borderEmphasized),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AstryxTokens.space2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isLocalImage)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 2, 4, 6),
                        child: Row(
                          children: [
                            Icon(
                              Icons.image_outlined,
                              size: 18,
                              color: tokens.textSecondary,
                            ),
                            const SizedBox(width: AstryxTokens.space2),
                            Expanded(
                              child: Text(
                                'Creating on this device',
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                            ),
                            TextButton(
                              onPressed: _showImageOptions,
                              child: const Text('Options'),
                            ),
                          ],
                        ),
                      ),
                    if (_attachments.isNotEmpty)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Wrap(
                          spacing: AstryxTokens.space2,
                          runSpacing: AstryxTokens.space1,
                          children: [
                            for (final attachment in _attachments)
                              InputChip(
                                label: Text(attachment.name),
                                onDeleted: () => setState(
                                  () => _attachments.remove(attachment),
                                ),
                              ),
                          ],
                        ),
                      ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        IconButton(
                          tooltip: 'Attach a file',
                          onPressed: widget.enabled && !generating
                              ? _pickFiles
                              : null,
                          icon: const Icon(AppIcons.paperclip),
                        ),
                        Expanded(
                          child: TextField(
                            controller: _textController,
                            focusNode: _focusNode,
                            enabled: widget.enabled && !generating,
                            minLines: 1,
                            maxLines: 6,
                            textInputAction: TextInputAction.newline,
                            decoration: InputDecoration(
                              hintText: isLocalImage
                                  ? 'Describe the image you want'
                                  : chatState.localMode
                                  ? 'Ask using the model on this device'
                                  : widget.enabled
                                  ? 'Write a follow-up…'
                                  : 'Connect an AI service to continue',
                              filled: false,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              disabledBorder: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: AstryxTokens.space2,
                                vertical: AstryxTokens.space3,
                              ),
                            ),
                            onSubmitted: (_) => _send(),
                          ),
                        ),
                        IconButton.filled(
                          tooltip: generating ? 'Stop' : 'Send',
                          onPressed: generating
                              ? ref.read(chatControllerProvider.notifier).stop
                              : widget.enabled
                              ? _send
                              : null,
                          icon: Icon(
                            generating ? AppIcons.stop : AppIcons.send,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
