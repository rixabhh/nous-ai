import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme/astryx_tokens.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_page_header.dart';
import '../../../shared/widgets/app_surface.dart';
import '../application/gallery_controller.dart';
import '../data/gallery_item.dart';
import 'image_preview_dialog.dart';

class GalleryScreen extends ConsumerWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final images = ref.watch(galleryImagesProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Images'),
        actions: [
          IconButton(
            tooltip: 'Refresh images',
            onPressed: () =>
                ref.read(galleryControllerProvider.notifier).loadImages(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: images.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => _GalleryMessage(
            icon: Icons.error_outline_rounded,
            title: 'Images could not be loaded',
            message: 'Check storage access, then try again.',
            actionLabel: 'Try again',
            onAction: () =>
                ref.read(galleryControllerProvider.notifier).loadImages(),
          ),
          data: (items) => items.isEmpty
              ? _GalleryMessage(
                  icon: Icons.image_outlined,
                  title: 'No saved images',
                  message:
                      'Images created in a conversation will appear here automatically.',
                  actionLabel: 'Start a request',
                  onAction: () => context.go(AppRoutes.chat),
                )
              : RefreshIndicator(
                  onRefresh: () =>
                      ref.read(galleryControllerProvider.notifier).loadImages(),
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      const SliverPadding(
                        padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
                        sliver: SliverToBoxAdapter(
                          child: AppPageHeader(
                            title: 'Saved images',
                            description:
                                'Review, share, or save images created in Nous.',
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
                        sliver: SliverGrid.builder(
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 260,
                                mainAxisExtent: 248,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                          itemCount: items.length,
                          itemBuilder: (context, index) => _ImageCard(
                            item: items[index],
                            onTap: () =>
                                ImagePreviewDialog.show(context, items[index]),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _GalleryMessage extends StatelessWidget {
  const _GalleryMessage({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: AppSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 28, color: context.astryx.textSecondary),
                const SizedBox(height: AstryxTokens.space4),
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: AstryxTokens.space2),
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.astryx.textSecondary,
                  ),
                ),
                const SizedBox(height: AstryxTokens.space6),
                AppButton(label: actionLabel, onPressed: onAction),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ImageCard extends StatelessWidget {
  const _ImageCard({required this.item, required this.onTap});

  final GalleryItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final file = File(item.filePath);
    return AppSurface(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AstryxTokens.radiusContainer),
              ),
              child: file.existsSync()
                  ? Hero(
                      tag: 'gallery_${item.filePath}',
                      child: Image.file(file, fit: BoxFit.cover),
                    )
                  : ColoredBox(
                      color: context.astryx.interactive,
                      child: Center(
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: context.astryx.textSecondary,
                        ),
                      ),
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AstryxTokens.space3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: AstryxTokens.space1),
                Text(
                  '${item.formattedDate} · ${item.formattedSize}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: context.astryx.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
