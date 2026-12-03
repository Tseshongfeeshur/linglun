import 'package:linglun/core/text/collation_of.dart';
import 'package:linglun/features/albums/album_info.dart';
import 'package:material_ui/material_ui.dart';

/// 曲库的排序依据。
enum AlbumsSort {
  title('专辑标题', Icons.title),
  artist('专辑艺术家', Icons.person);

  const new(this.label, this.icon);

  final String label;
  final IconData icon;

  /// 返回该曲目在当前排序依据下的分组键。
  /// 不分组的排序依据返回 null。
  String? groupSource(AlbumInfo m) => switch (this) {
    AlbumsSort.title => m.titleCollation.group,
    AlbumsSort.artist => m.artistCollation.group,
  };
}

/// 排序状态：依据 + 是否降序。
@immutable
class AlbumsSortState {
  final AlbumsSort method;
  final bool descending;
  const new(this.method, this.descending);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AlbumsSortState &&
        method == other.method &&
        descending == other.descending;
  }

  AlbumsSortState copyWith({AlbumsSort? method, bool? descending}) =>
      AlbumsSortState(method ?? this.method, descending ?? this.descending);

  @override
  int get hashCode => Object.hash(method, descending);
}

/// 返回排好序的新列表（不修改入参）。
List<AlbumInfo> sortAlbums(List<AlbumInfo> list, AlbumsSortState sortState) {
  final result = [...list];
  switch (sortState.method) {
    case AlbumsSort.title:
      result.sort(
        (a, b) => compareCollations(a.titleCollation, b.titleCollation),
      );
    case AlbumsSort.artist:
      result.sort(
        (a, b) => compareCollations(a.artistCollation, b.artistCollation),
      );
  }

  return sortState.descending ? result.reversed.toList() : result;
}
