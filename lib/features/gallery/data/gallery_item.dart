/// Model for a single gallery image.
class GalleryItem {
  const GalleryItem({
    required this.id,
    required this.url,
    required this.title,
    this.isFavorite = false,
  });

  final String id;
  final String url;
  final String title;
  final bool isFavorite;

  GalleryItem copyWith({
    String? id,
    String? url,
    String? title,
    bool? isFavorite,
  }) {
    return GalleryItem(
      id: id ?? this.id,
      url: url ?? this.url,
      title: title ?? this.title,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
