import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/features/library/processer/sort/sort_state.dart';

class _SortNotifier extends Notifier<SortState> {
  @override
  build() {
    // 默认按标题升序。
    return const SortState(TrackSort.title, false);
  }

  void onChanged(SortState target) {
    state = target;
  }
}

final sortProvider = NotifierProvider<_SortNotifier, SortState>(
  _SortNotifier.new,
);
