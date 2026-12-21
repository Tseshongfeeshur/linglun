import 'package:flutter/foundation.dart';

class SelectState {
  final bool selecting;
  final Set<String> selected;

  new({required this.selecting, required Set<String> selected})
    // 不可变
    : selected = Set.unmodifiable(selected);

  SelectState copyWith({bool? selecting, Set<String>? selected}) {
    return SelectState(
      selecting: selecting ?? this.selecting,
      selected: selected ?? this.selected,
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
