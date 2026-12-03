import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/features/library/processer/sort/sort_state.dart';
import 'package:linglun/features/library/processer/sort/library_sort_provider.dart';
import 'package:material_ui/material_ui.dart';

class SortButton extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sortConfig = ref.watch(librarySortProvider);

    return PopupMenuButton<TrackSort>(
      popUpAnimationStyle: AnimationStyle(
        curve: Curves.easeInOutCubic,
        reverseCurve: Curves.easeInOutCubic,
        reverseDuration: 140.ms,
      ),
      // 点已选中的项 = 翻转升降序；点别的项 = 切换依据，并重置为升序。
      onSelected: (value) {
        if (sortConfig.method == value) {
          ref
              .read(librarySortProvider.notifier)
              .onChanged(
                sortConfig.copyWith(descending: !sortConfig.descending),
              );
        } else {
          ref
              .read(librarySortProvider.notifier)
              .onChanged(SortState(value, false));
        }
      },
      initialValue: sortConfig.method,
      itemBuilder: (context) => TrackSort.values
          .map(
            (item) => PopupMenuItem(
              value: item,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(item.icon),
                  const SizedBox(width: 12),
                  Text(item.label),
                  const Spacer(),

                  if (item == sortConfig.method)
                    Icon(
                      (sortConfig.descending
                          ? Icons.arrow_drop_down
                          : Icons.arrow_drop_up),
                    ),
                ],
              ),
            ),
          )
          .toList(),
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
