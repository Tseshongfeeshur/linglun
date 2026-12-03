import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/features/library/processer/sort/library_sort_state.dart';
import 'package:linglun/features/library/processer/sort/library_sort_provider.dart';
import 'package:material_ui/material_ui.dart';

class LibrarySortButton extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sortState = ref.watch(librarySortProvider);

    return PopupMenuButton<LibrarySort>(
      popUpAnimationStyle: AnimationStyle(
        curve: Curves.easeInOutCubic,
        reverseCurve: Curves.easeInOutCubic,
        reverseDuration: 140.ms,
      ),
      // 点已选中的项 = 翻转升降序；点别的项 = 切换依据，并重置为升序。
      onSelected: (value) {
        if (sortState.method == value) {
          ref
              .read(librarySortProvider.notifier)
              .onChanged(sortState.copyWith(descending: !sortState.descending));
        } else {
          ref
              .read(librarySortProvider.notifier)
              .onChanged(LibrarySortState(value, false));
        }
      },
      initialValue: sortState.method,
      itemBuilder: (context) => LibrarySort.values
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
