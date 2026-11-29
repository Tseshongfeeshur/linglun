import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/features/library/multicheck/multicheck_state.dart';

class _MulticheckNotifier extends Notifier<MulticheckState> {
  @override
  build() {
    // 默认按标题升序。
    return MulticheckState(checking: false, checkedSourceKeys: {});
  }

  void start() =>
      state = MulticheckState(checking: true, checkedSourceKeys: {});

  void insert(String sourceKey) => state = state.insert(sourceKey);
  void remove(String sourceKey) => state = state.remove(sourceKey);

  Set<String> done() {
    final result = state.checkedSourceKeys;
    state = state.clear();
    return result;
  }

  void toggle() {
    if (state.checking) {
      done();
    } else {
      start();
    }
  }
}

final multicheckProvider =
    NotifierProvider<_MulticheckNotifier, MulticheckState>(
      _MulticheckNotifier.new,
    );
