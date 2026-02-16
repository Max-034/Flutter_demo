import 'package:flutter/material.dart';

import '../../data/gallery_item.dart';
import '../../domain/gallery_store.dart';
import 'bento_grid_item.dart';

/// Bento Box layout: mixed cell sizes (1x1, 2x1, 1x2) for visual interest.
class BentoGrid extends StatelessWidget {
  const BentoGrid({
    super.key,
    required this.items,
    required this.store,
    required this.onItemTap,
  });

  final List<GalleryItem> items;
  final GalleryStore store;
  final void Function(GalleryItem item) onItemTap;

  /// Bento pattern: [1, 2, 1, 1, 2, 1, 1, 1, 2] -> some cells span 2 rows or 2 cols
  static const List<int> _flexRows = [2, 1, 2, 1, 1, 2, 1, 1, 2];
  static const List<int> _flexCols = [1, 2, 1, 1, 1, 1, 2, 1, 1];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;
        const crossCount = 3;
        final cellWidth =
            (constraints.maxWidth - spacing * (crossCount - 1)) / crossCount;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          child: Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: List.generate(items.length, (index) {
              final item = items[index];
              final rowFlex = index < _flexRows.length
                  ? _flexRows[index]
                  : 1;
              final colFlex = index < _flexCols.length
                  ? _flexCols[index]
                  : 1;
              final width = cellWidth * colFlex + (colFlex > 1 ? spacing : 0);
              final height = cellWidth * rowFlex + (rowFlex > 1 ? spacing : 0);

              return SizedBox(
                width: width,
                height: height,
                child: BentoGridItem(
                  item: item,
                  store: store,
                  onTap: () => onItemTap(item),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
