import 'package:flutter/foundation.dart';

class SelectState {
  final bool selecting;
  final Set<String> selected;

  new({required this.selecting, required this.selected});

  SelectState copyWith({bool? selecting, Set<String>? selected}) {
    return SelectState(
      selecting: selecting ?? this.selecting,
      // 建议用 Set.of 创建新集合，避免外部直接修改同一份 Set 实例
      // TODO: [perf] 注释说“见下方说明”但没有说明；select() 已经新建了一个
      //   Set，这里再 Set.of 一遍，选中 k 项时每次点击复制两次。
      selected: selected != null
          ? Set<String>.of(selected)
          : this.selected, // 见下方说明
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SelectState &&
        selecting == other.selecting &&
        setEquals(selected, other.selected);
  }

  @override
  int get hashCode =>
      // TODO: [perf] 每次算 hashCode 都复制+排序整个集合；集合无序，用
      //   Object.hashAllUnordered(selected)。
      Object.hash(selecting, Object.hashAll(([...selected]..sort())));
}
