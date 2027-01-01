import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/processor/sort/sort_option.dart';
import 'package:linglun/core/processor/sort/sort_state.dart';

class SortNotifier<E, T extends SortOption<E>>
    extends Notifier<SortState<E, T>> {
  /// 默认排序依据
  final SortState<E, T> initial;
  new({required this.initial});

  @override
  build() {
    return initial;
  }

  void setSort(SortState<E, T> target) {
    state = target;
  }
}
