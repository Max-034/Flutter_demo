import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/gallery/presentation/gallery_screen.dart';
import 'features/gallery/domain/gallery_store.dart';

void main() {
  final galleryStore = GalleryStore();
  runApp(PersonalGalleryApp(galleryStore: galleryStore));
}

class PersonalGalleryApp extends StatelessWidget {
  const PersonalGalleryApp({super.key, required this.galleryStore});

  final GalleryStore galleryStore;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Personal Gallery',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: GalleryScreen(store: galleryStore),
    );
  }
}
