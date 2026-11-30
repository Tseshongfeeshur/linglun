import 'package:flutter/foundation.dart';

class MulticheckState {
  final bool checking;
  final Set<String> selected;

  new({required this.checking, required this.selected});

  MulticheckState copyWith({bool? checking, Set<String>? checkedSourceKeys}) {
    return MulticheckState(
      checking: checking ?? this.checking,
      // 建议用 Set.of 创建新集合，避免外部直接修改同一份 Set 实例
      selected: checkedSourceKeys != null
          ? Set<String>.of(checkedSourceKeys)
          : this.selected, // 见下方说明
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MulticheckState &&
        checking == other.checking &&
        setEquals(selected, other.selected);
  }

  @override
  int get hashCode =>
      Object.hash(checking, Object.hashAll(([...selected]..sort())));
}
