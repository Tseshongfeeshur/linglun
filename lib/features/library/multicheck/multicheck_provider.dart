import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/features/library/multicheck/multicheck_state.dart';

class _MulticheckNotifier extends Notifier<MulticheckState> {
  @override
  build() {
    // 默认按标题升序。
    return MulticheckState(checking: false, selected: {});
  }

  void start() => state = MulticheckState(checking: true, selected: {});

  void add(List<String> sourceKeys) {
    state = state.copyWith(
      checkedSourceKeys: {...state.selected, ...sourceKeys},
    );
  }

  void remove(List<String> sourceKeys) => state = state.copyWith(
    checkedSourceKeys: {
      ...state.selected.where((i) => !sourceKeys.contains(i)),
    },
  );

  Set<String> done() {
    final result = state.selected;
    state = MulticheckState(checking: false, selected: {});
    return result;
  }
}

final multicheckProvider =
    NotifierProvider<_MulticheckNotifier, MulticheckState>(
      _MulticheckNotifier.new,
    );
