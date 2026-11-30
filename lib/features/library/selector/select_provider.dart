import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/features/library/selector/select_state.dart';

class _SelectNotifier extends Notifier<SelectState> {
  @override
  build() {
    // 默认按标题升序。
    return SelectState(checking: false, selected: {});
  }

  void start() => state = SelectState(checking: true, selected: {});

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
    state = SelectState(checking: false, selected: {});
    return result;
  }
}

final selectProvider = NotifierProvider<_SelectNotifier, SelectState>(
  _SelectNotifier.new,
);
