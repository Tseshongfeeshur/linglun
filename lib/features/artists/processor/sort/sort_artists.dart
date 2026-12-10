import 'package:linglun/core/processor/sort/sort_option.dart';
import 'package:linglun/core/processor/sort/sort_state.dart';
import 'package:linglun/core/text/collation_of.dart';
import 'package:linglun/features/artists/artist_info.dart';
import 'package:material_ui/material_ui.dart';

/// 艺术家列表的排序依据。
enum ArtistsSort implements SortOption {
  title('姓名', Icons.person),
  trackCount('曲目数量', Icons.playlist_play);

  const new(this.label, this.icon);

  @override
  final String label;
  @override
  final IconData icon;

  /// 返回该艺术家在当前排序依据下的分组键。
  /// 不分组的排序依据返回 null。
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

  return sortState.descending ? result.reversed.toList() : result;
}
