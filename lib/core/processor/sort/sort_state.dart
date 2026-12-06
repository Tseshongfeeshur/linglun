import 'package:linglun/core/processor/sort/sort_option.dart';
import 'package:material_ui/material_ui.dart';

/// 排序状态：依据 + 是否降序。
@immutable
class SortState<T extends SortOption> {
  final T method;
  final bool descending;
  const new(this.method, this.descending);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SortState<T> &&
        method == other.method &&
        descending == other.descending;
  }

  @override
  int get hashCode => Object.hash(method, descending);

  SortState<T> copyWith({T? method, bool? descending}) =>
      SortState<T>(method ?? this.method, descending ?? this.descending);
}
