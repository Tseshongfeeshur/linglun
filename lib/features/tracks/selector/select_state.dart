import 'package:flutter/foundation.dart';

class SelectState {
  final bool selecting;
  final Set<String> selected;

  new({required this.selecting, required this.selected});

  SelectState copyWith({bool? selecting, Set<String>? selected}) {
    return SelectState(
      selecting: selecting ?? this.selecting,
      // 建议用 Set.of 创建新集合，避免外部直接修改同一份 Set 实例
      // TODO: [perf] select() 已经新建了一个 Set，这里再 Set.of 一遍，
      // 选中 k 项时每次点击复制两次。
      selected: selected != null ? Set<String>.of(selected) : this.selected,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SelectState &&
        selecting == other.selecting &&
        setEquals(selected, other.selected);
  }

  @override
  int get hashCode => Object.hash(selecting, Object.hashAllUnordered(selected));
}
