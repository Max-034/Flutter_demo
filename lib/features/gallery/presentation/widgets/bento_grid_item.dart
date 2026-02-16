import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../data/gallery_item.dart';
import '../../domain/gallery_store.dart';
import 'image_file_widget_stub.dart' if (dart.library.io) 'image_file_widget_io.dart' as image_file;

/// Single Bento-style grid cell with soft shadow (skeuomorphism) and Hero.
class BentoGridItem extends StatelessWidget {
  const BentoGridItem({
    super.key,
    required this.item,
    required this.store,
    required this.onTap,
  });

  final GalleryItem item;
  final GalleryStore store;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Hero(
      tag: 'gallery_${item.id}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? Colors.black.withValues(alpha: 0.4)
                      : Colors.black.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                  spreadRadius: 0,
                ),
                BoxShadow(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.03)
                      : Colors.white.withValues(alpha: 0.8),
                  blurRadius: 0,
                  offset: const Offset(0, -1),
                  spreadRadius: 0,
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _buildImage(theme),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Observer(
                    builder: (_) {
                      final fav = store.isFavorite(item.id);
                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => store.toggleFavorite(item.id),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface
                                  .withValues(alpha: 0.7),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.15),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              fav ? Icons.favorite : Icons.favorite_border,
                              size: 22,
                              color: fav
                                  ? Colors.red.shade400
                                  : theme.colorScheme.onSurface
                                      .withValues(alpha: 0.7),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 24, 12, 12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.5),
                        ],
                      ),
                    ),
                    child: Text(
                      item.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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

  Widget _buildImage(ThemeData theme) {
    final errorWidget = Container(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.broken_image_outlined,
        color: theme.colorScheme.outline,
        size: 40,
      ),
    );

    if (item.url.startsWith('memory:')) {
      final id = item.url.substring(7);
      final bytes = store.getImageBytes(id);
      if (bytes == null) return errorWidget;
      return Image.memory(bytes, fit: BoxFit.cover, errorBuilder: (_, __, ___) => errorWidget);
    }

    if (item.url.startsWith('file://')) {
      final path = item.url.substring(7);
      return image_file.imageFileWidget(path, fit: BoxFit.cover, errorWidget: errorWidget);
    }

    return CachedNetworkImage(
      imageUrl: item.url,
      fit: BoxFit.cover,
      placeholder: (_, __) => Container(
        color: theme.colorScheme.surfaceContainerHighest,
        child: const Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
      errorWidget: (_, __, ___) => Container(
        color: theme.colorScheme.surfaceContainerHighest,
        child: Icon(
          Icons.broken_image_outlined,
          color: theme.colorScheme.outline,
          size: 40,
        ),
      ),
    );
  }
}
