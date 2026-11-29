import 'package:flutter_animate/flutter_animate.dart';
import 'package:linglun/features/library/process_tracks/sort_tracks.dart';
import 'package:material_ui/material_ui.dart';

class SortButton extends StatelessWidget {
  final SortConfig sortConfig;
  final ValueChanged<SortConfig> onSortChanged;

  const new({super.key, required this.sortConfig, required this.onSortChanged});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<TrackSort>(
      popUpAnimationStyle: AnimationStyle(
        curve: Curves.easeInOutCubic,
        reverseCurve: Curves.easeInOutCubic,
        reverseDuration: 140.ms,
      ),
      // 点已选中的项 = 翻转升降序；点别的项 = 切换依据，并重置为升序。
      onSelected: (value) {
        if (sortConfig.method == value) {
          onSortChanged(
            sortConfig.copyWith(descending: !sortConfig.descending),
          );
        } else {
          onSortChanged(sortConfig.copyWith(method: value, descending: false));
        }
      },
      initialValue: sortConfig.method,
      itemBuilder: (context) => [
        for (final item in TrackSort.values)
          PopupMenuItem(
            value: item,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  item == sortConfig.method
                      ? (sortConfig.descending
                            ? Icons.arrow_downward
                            : Icons.arrow_upward)
                      : item.icon,
                ),
                const SizedBox(width: 12),
                Text(item.label),
              ],
            ),
          ),
      ],
      tooltip: '排序依据',
      icon: Stack(
        children: [
          const Icon(Icons.sort),
          Positioned(
            right: 0,
            bottom: 0,
            child: Icon(sortConfig.method.icon, size: 12),
          ),
        ],
      ),
    );
  }
}
