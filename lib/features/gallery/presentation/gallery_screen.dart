import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:image_picker/image_picker.dart';

import '../data/gallery_item.dart';
import '../domain/gallery_store.dart';
import 'screens/camera_capture_screen.dart';
import 'screens/image_detail_screen.dart';
import 'widgets/bento_grid.dart';
import 'widgets/glass_nav_bar.dart';

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key, required this.store});

  final GalleryStore store;

  void _showPickImageSheet(BuildContext galleryContext) {
    showModalBottomSheet<void>(
      context: galleryContext,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        decoration: BoxDecoration(
          color: Theme.of(sheetContext).colorScheme.surfaceContainerHighest,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Add photo',
                style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Icon(Icons.photo_library, color: Theme.of(sheetContext).colorScheme.primary),
                title: const Text('Open Gallery'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  store.pickImage(ImageSource.gallery).then((added) {
                    if (galleryContext.mounted && added) {
                      ScaffoldMessenger.of(galleryContext).showSnackBar(
                        const SnackBar(content: Text('Photo added')),
                      );
                    }
                  });
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt, color: Theme.of(sheetContext).colorScheme.primary),
                title: const Text('Take Photo'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  if (kIsWeb) {
                    Navigator.of(galleryContext).push<Uint8List>(
                      MaterialPageRoute(
                        builder: (context) => const CameraCaptureScreen(),
                      ),
                    ).then((bytes) {
                      if (bytes != null && galleryContext.mounted) {
                        store.addImageFromBytes(bytes, title: 'Photo');
                        ScaffoldMessenger.of(galleryContext).showSnackBar(
                          const SnackBar(content: Text('Photo added')),
                        );
                      }
                    });
                  } else {
                    store.pickImage(ImageSource.camera).then((added) {
                      if (galleryContext.mounted && added) {
                        ScaffoldMessenger.of(galleryContext).showSnackBar(
                          const SnackBar(content: Text('Photo added')),
                        );
                      }
                    });
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showPickImageSheet(context),
        child: const Icon(Icons.add),
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            expandedHeight: 100,
            floating: true,
            title: const Text(
              'Gallery',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                letterSpacing: -0.5,
              ),
            ),
          ),
        ],
        body: Observer(
          builder: (_) {
            final items = store.displayedImages;
            final filterLabel =
                store.filter == GalleryFilter.favorites ? 'favorites' : 'all';
            return Column(
              children: [
                Expanded(
                  child: items.isEmpty
                      ? Center(
                          child: Text(
                            store.filter == GalleryFilter.favorites
                                ? 'No favorites yet'
                                : 'No images',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.6),
                                ),
                          ),
                        )
                      : BentoGrid(
                          items: items,
                          store: store,
                          onItemTap: (GalleryItem item) => _openDetail(context, item),
                        ),
                ),
                GlassNavBar(
                  currentFilter: filterLabel,
                  favoritesCount: store.favoritesCount,
                  onFilterChanged: (value) {
                    store.setFilter(
                      value == 'favorites'
                          ? GalleryFilter.favorites
                          : GalleryFilter.all,
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, GalleryItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ImageDetailScreen(item: item, store: store),
      ),
    );
  }
}
