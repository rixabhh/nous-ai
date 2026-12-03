import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/astryx_tokens.dart';
import '../../../shared/widgets/app_button.dart';
import '../application/gallery_controller.dart';
import '../data/gallery_item.dart';

class ImagePreviewDialog extends ConsumerStatefulWidget {
  const ImagePreviewDialog({super.key, required this.item});

  final GalleryItem item;

  static Future<void> show(BuildContext context, GalleryItem item) =>
      showDialog<void>(
        context: context,
        barrierColor: Colors.black,
        builder: (_) => ImagePreviewDialog(item: item),
      );

  @override
  ConsumerState<ImagePreviewDialog> createState() => _ImagePreviewDialogState();
}

class _ImagePreviewDialogState extends ConsumerState<ImagePreviewDialog> {
  bool _saving = false;
  bool _sharing = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    final saved = await ref
        .read(galleryControllerProvider.notifier)
        .saveToPhoneGallery(widget.item);
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved ? 'Saved to Pictures/Nous.' : 'The image could not be saved.',
        ),
      ),
    );
  }

  Future<void> _share() async {
    setState(() => _sharing = true);
    await ref.read(galleryControllerProvider.notifier).shareImage(widget.item);
    if (mounted) setState(() => _sharing = false);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this image?'),
        content: const Text(
          'This removes the image from Nous. A copy already saved elsewhere remains unchanged.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep image'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(galleryControllerProvider.notifier).deleteImage(widget.item);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final file = File(widget.item.filePath);
    return Theme(
      data: ThemeData.dark(useMaterial3: true),
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.item.fileName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                '${widget.item.formattedDate} · ${widget.item.formattedSize}',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.white70),
              ),
            ],
          ),
          leading: IconButton(
            tooltip: 'Close image',
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded),
          ),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: file.existsSync()
                    ? Center(
                        child: InteractiveViewer(
                          minScale: 0.8,
                          maxScale: 4,
                          child: Hero(
                            tag: 'gallery_${widget.item.filePath}',
                            child: Image.file(file, fit: BoxFit.contain),
                          ),
                        ),
                      )
                    : const Center(
                        child: Text('This image file is no longer available.'),
                      ),
              ),
              ColoredBox(
                color: const Color(0xFF0D0D0F),
                child: Padding(
                  padding: const EdgeInsets.all(AstryxTokens.space4),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: AstryxTokens.space2,
                    runSpacing: AstryxTokens.space2,
                    children: [
                      AppButton(
                        label: _saving ? 'Saving…' : 'Save a copy',
                        icon: Icons.download_outlined,
                        onPressed: _saving || !file.existsSync() ? null : _save,
                      ),
                      AppButton(
                        label: _sharing ? 'Sharing…' : 'Share',
                        icon: Icons.share_outlined,
                        variant: AppButtonVariant.outlined,
                        onPressed: _sharing || !file.existsSync()
                            ? null
                            : _share,
                      ),
                      AppButton(
                        label: 'Delete',
                        icon: Icons.delete_outline_rounded,
                        variant: AppButtonVariant.text,
                        onPressed: _delete,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
