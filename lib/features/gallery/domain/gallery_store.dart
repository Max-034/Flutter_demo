import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:mobx/mobx.dart';

import 'file_saver_stub.dart' if (dart.library.io) 'file_saver_io.dart' as file_saver;
import '../data/gallery_item.dart';
import 'gallery_memory_cache.dart';

part 'gallery_store.g.dart';

enum GalleryFilter { all, favorites }

class GalleryStore = GalleryStoreBase with _$GalleryStoreBase;

abstract class GalleryStoreBase with Store {
  @observable
  ObservableList<GalleryItem> images = ObservableList<GalleryItem>.of(
    _initialImages,
  );

  @observable
  GalleryFilter filter = GalleryFilter.all;

  @computed
  List<GalleryItem> get displayedImages {
    if (filter == GalleryFilter.favorites) {
      return images.where((i) => i.isFavorite).toList();
    }
    return images.toList();
  }

  @computed
  int get favoritesCount => images.where((i) => i.isFavorite).length;

  @action
  void toggleFavorite(String id) {
    final index = images.indexWhere((i) => i.id == id);
    if (index == -1) return;
    final item = images[index];
    images[index] = item.copyWith(isFavorite: !item.isFavorite);
  }

  @action
  void setFilter(GalleryFilter value) {
    filter = value;
  }

  /// Returns the in-memory image bytes for a [GalleryItem] with url starting with 'memory:'.
  /// Used on web where file paths are not available.
  Uint8List? getImageBytes(String id) => GalleryMemoryCache.cache[id];

  /// Adds an image from raw bytes (e.g. from web camera capture). Use on web when using the camera package.
  @action
  void addImageFromBytes(Uint8List bytes, {String title = 'Photo'}) {
    final id = 'local_${DateTime.now().millisecondsSinceEpoch}';
    GalleryMemoryCache.cache[id] = bytes;
    runInAction(() {
      images.insert(
        0,
        GalleryItem(
          id: id,
          url: 'memory:$id',
          title: title,
          isFavorite: false,
        ),
      );
      filter = GalleryFilter.all;
    });
  }

  @action
  Future<bool> pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final XFile? xFile = await picker.pickImage(source: source);
      if (xFile == null) return false;

      final id = 'local_${DateTime.now().millisecondsSinceEpoch}';
      final title = source == ImageSource.camera ? 'Photo' : 'From Gallery';
      String url;

      if (kIsWeb) {
        final bytes = Uint8List.fromList(await xFile.readAsBytes());
        GalleryMemoryCache.cache[id] = bytes;
        url = 'memory:$id';
      } else {
        final savedPath = await file_saver.savePickedImageToFile(xFile);
        url = 'file://$savedPath';
      }

      runInAction(() {
        images.insert(
          0,
          GalleryItem(
            id: id,
            url: url,
            title: title,
            isFavorite: false,
          ),
        );
        // So the new photo is visible even when "Favorites" filter is on
        filter = GalleryFilter.all;
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  bool isFavorite(String id) {
    final index = images.indexWhere((i) => i.id == id);
    return index != -1 && images[index].isFavorite;
  }
}

// Dummy Unsplash images (source.unsplash.com)
const List<GalleryItem> _initialImages = [
  GalleryItem(
    id: '1',
    url: 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800',
    title: 'Mountain Peak',
    isFavorite: false,
  ),
  GalleryItem(
    id: '2',
    url: 'https://images.unsplash.com/photo-1469474968028-56623f02e42e?w=800',
    title: 'Forest Path',
    isFavorite: true,
  ),
  GalleryItem(
    id: '3',
    url: 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=800',
    title: 'Lakeside',
    isFavorite: false,
  ),
  GalleryItem(
    id: '4',
    url: 'https://images.unsplash.com/photo-1472214103451-9374bd1c798e?w=800',
    title: 'Valley',
    isFavorite: true,
  ),
  GalleryItem(
    id: '5',
    url: 'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=800',
    title: 'Golden Hour',
    isFavorite: false,
  ),
  GalleryItem(
    id: '6',
    url: 'https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?w=800',
    title: 'Misty Hills',
    isFavorite: false,
  ),
  GalleryItem(
    id: '7',
    url: 'https://images.unsplash.com/photo-1519681393784-d120267933ba?w=800',
    title: 'Snow Summit',
    isFavorite: true,
  ),
  GalleryItem(
    id: '8',
    url: 'https://images.unsplash.com/photo-1501854140801-50d01698950b?w=800',
    title: 'Autumn Woods',
    isFavorite: false,
  ),
  GalleryItem(
    id: '9',
    url: 'https://images.unsplash.com/photo-1426604966848-d7adac402bff?w=800',
    title: 'Meadow',
    isFavorite: false,
  ),
];
