// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gallery_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic

mixin _$GalleryStoreBase on GalleryStoreBase {
  late final _$imagesAtom = Atom(name: 'GalleryStoreBase.images');

  @override
  ObservableList<GalleryItem> get images {
    _$imagesAtom.reportRead();
    return super.images;
  }

  @override
  set images(ObservableList<GalleryItem> value) {
    _$imagesAtom.reportWrite(value, super.images, () {
      super.images = value;
    });
  }

  late final _$filterAtom = Atom(name: 'GalleryStoreBase.filter');

  @override
  GalleryFilter get filter {
    _$filterAtom.reportRead();
    return super.filter;
  }

  @override
  set filter(GalleryFilter value) {
    _$filterAtom.reportWrite(value, super.filter, () {
      super.filter = value;
    });
  }

  late final _$displayedImagesComputed = Computed<List<GalleryItem>>(() => super.displayedImages, name: 'GalleryStoreBase.displayedImages');

  @override
  List<GalleryItem> get displayedImages {
    return (_$displayedImagesComputed.value);
  }

  late final _$favoritesCountComputed = Computed<int>(() => super.favoritesCount, name: 'GalleryStoreBase.favoritesCount');

  @override
  int get favoritesCount {
    return (_$favoritesCountComputed.value);
  }

  late final _$_GalleryStoreBaseActionController = ActionController(name: 'GalleryStoreBase');

  @override
  void toggleFavorite(String id) {
    final _$actionInfo = _$_GalleryStoreBaseActionController.startAction(name: 'GalleryStoreBase.toggleFavorite');
    try {
      return super.toggleFavorite(id);
    } finally {
      _$_GalleryStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setFilter(GalleryFilter value) {
    final _$actionInfo = _$_GalleryStoreBaseActionController.startAction(name: 'GalleryStoreBase.setFilter');
    try {
      return super.setFilter(value);
    } finally {
      _$_GalleryStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void addImageFromBytes(Uint8List bytes, {String title = 'Photo'}) {
    final _$actionInfo = _$_GalleryStoreBaseActionController.startAction(name: 'GalleryStoreBase.addImageFromBytes');
    try {
      return super.addImageFromBytes(bytes, title: title);
    } finally {
      _$_GalleryStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  Future<bool> pickImage(ImageSource source) {
    final _$actionInfo = _$_GalleryStoreBaseActionController.startAction(name: 'GalleryStoreBase.pickImage');
    try {
      return super.pickImage(source);
    } finally {
      _$_GalleryStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
images: ${images.toString()},
filter: ${filter.toString()},
displayedImages: ${displayedImages.toString()},
favoritesCount: ${favoritesCount.toString()}
''';
  }
}
