import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../data/gallery_item.dart';
import '../../domain/gallery_store.dart';
import '../widgets/image_file_widget_stub.dart' if (dart.library.io) '../widgets/image_file_widget_io.dart' as image_file;

/// Full-screen image view with Hero transition and favorite toggle.
class ImageDetailScreen extends StatelessWidget {
  const ImageDetailScreen({
    super.key,
    required this.item,
    required this.store,
  });

  final GalleryItem item;
  final GalleryStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Hero(
            tag: 'gallery_${item.id}',
            child: _buildDetailImage(theme),
          ),
          Positioned(
            top: MediaQuery.paddingOf(context).top,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      style: IconButton.styleFrom(
                        backgroundColor: theme.colorScheme.surface
                            .withValues(alpha: 0.8),
                      ),
                    ),
                    Observer(
                      builder: (_) {
                        final fav = store.isFavorite(item.id);
                        return IconButton(
                          onPressed: () => store.toggleFavorite(item.id),
                          icon: Icon(
                            fav ? Icons.favorite : Icons.favorite_border,
                            color: fav ? Colors.red.shade400 : null,
                          ),
                          style: IconButton.styleFrom(
                            backgroundColor: theme.colorScheme.surface
                                .withValues(alpha: 0.8),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                24,
                20,
                24,
                20 + MediaQuery.paddingOf(context).bottom,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    theme.colorScheme.surface.withValues(alpha: 0.9),
                  ],
                ),
              ),
              child: Text(
                item.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailImage(ThemeData theme) {
    const errorWidget = Center(child: Icon(Icons.broken_image_outlined, size: 64));

    if (item.url.startsWith('memory:')) {
      final id = item.url.substring(7);
      final bytes = store.getImageBytes(id);
      if (bytes == null) return errorWidget;
      return Image.memory(bytes, fit: BoxFit.contain, errorBuilder: (_, __, ___) => errorWidget);
    }

    if (item.url.startsWith('file://')) {
      final path = item.url.substring(7);
      return image_file.imageFileWidget(path, fit: BoxFit.contain, errorWidget: errorWidget);
    }

    return CachedNetworkImage(
      imageUrl: item.url,
      fit: BoxFit.contain,
      placeholder: (_, __) => const Center(child: CircularProgressIndicator()),
      errorWidget: (_, __, ___) => errorWidget,
    );
  }
}
