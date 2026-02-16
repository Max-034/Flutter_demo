import 'dart:typed_data';

/// In-memory image bytes for web (where dart:io File is not available).
/// Both the store and the UI read/write this.
final class GalleryMemoryCache {
  GalleryMemoryCache._();

  static final Map<String, Uint8List> cache = {};
}
