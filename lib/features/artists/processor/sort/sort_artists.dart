import 'package:linglun/core/processor/sort/sort_option.dart';
import 'package:linglun/core/processor/sort/sort_state.dart';
import 'package:linglun/core/text/collation_of.dart';
import 'package:linglun/features/artists/artist_info.dart';
import 'package:material_ui/material_ui.dart';

/// 艺术家列表的排序依据。
enum ArtistsSort implements SortOption {
  // TODO: [naming] 枚举值叫 title，标签却是“姓名”，排序的字段是 artist.name →
  //   改名 name。
  title('姓名', Icons.person),
  trackCount('曲目数量', Icons.playlist_play);

  const new(this.label, this.icon);

  @override
  final String label;
  @override
  final IconData icon;

  /// 返回该艺术家在当前排序依据下的分组键。
  /// 不分组的排序依据返回 null。
  // TODO: [dead] groupSource 没有任何调用（只有 TracksSort 的在 groupTracks
  //   里用到），albums 里同理。要么删掉，要么等艺术家/专辑页做字母索引时再统
  //   一设计一个通用分组层，别每个枚举各留一份。
  String? groupSource(ArtistInfo m) => switch (this) {
    ArtistsSort.title => m.nameCollation.group,
    _ => null,
  };
}

/// 返回排好序的新列表（不修改入参）。
List<ArtistInfo> sortArtists(
  List<ArtistInfo> list,
  SortState<ArtistsSort> sortState,
) {
  final result = [...list];

  int nameSort(ArtistInfo a, ArtistInfo b) =>
      compareCollations(a.nameCollation, b.nameCollation);

  switch (sortState.method) {
    case ArtistsSort.title:
      result.sort((a, b) {
        final name = nameSort(a, b);
        if (name != 0) return name;
        return a.id.compareTo(b.id);
      });
    case ArtistsSort.trackCount:
      result.sort((a, b) {
        final trackCount = a.tracks.length.compareTo(b.tracks.length);
        if (trackCount != 0) return trackCount;
        final name = nameSort(a, b);
        if (name != 0) return name;
        return a.id.compareTo(b.id);
      });
  }

  // TODO: [design] 降序是整体反转，连“曲目数相同按姓名升序”的二级键也被反转（
  //   同数量的艺术家变成 Z→A）。多数人期望只反转主键：把 descending 传进比较
  //   器，`r = 主键比较; if (r != 0) return desc ? -r : r;` 二级键保持升序。
  //   albums/tracks 同理。
  return sortState.descending ? result.reversed.toList() : result;
}
