import 'package:flutter_animate/flutter_animate.dart';
import 'package:linglun/core/processor/sort/sort_option.dart';
import 'package:linglun/core/processor/sort/sort_state.dart';
import 'package:material_ui/material_ui.dart';

class SortButton<T extends SortOption> extends StatelessWidget {
  final List<T> values;
  final SortState<T> sortState;
  final ValueChanged<SortState<T>> setSort;

  const new({
    super.key,
    required this.values,
    required this.sortState,
    required this.setSort,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      popUpAnimationStyle: AnimationStyle(
        curve: Curves.easeInOutCubic,
        reverseCurve: Curves.easeInOutCubic,
        reverseDuration: 140.ms,
      ),
      // 点已选中的项 = 翻转升降序；点别的项 = 切换依据，并重置为升序。
      onSelected: (value) {
        if (sortState.method == value) {
          setSort(sortState.copyWith(descending: !sortState.descending));
        } else {
          setSort(SortState<T>(value, false));
        }
      },
      initialValue: sortState.method,
      itemBuilder: (context) => values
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

                  if (item == sortState.method)
                    Icon(
                      (sortState.descending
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
            child: Icon(sortState.method.icon, size: 12),
          ),
        ],
      ),
    );
  }
}
