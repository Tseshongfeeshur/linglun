import 'package:linglun/core/processor/sort/compare_chain.dart';
import 'package:linglun/core/processor/sort/sort_option.dart';
import 'package:linglun/core/processor/sort/sort_state.dart';
import 'package:linglun/core/tracks_repo/models/artist_info.dart';
import 'package:material_ui/material_ui.dart';

/// 艺术家列表的排序依据。
enum ArtistsSort implements SortOption<ArtistInfo> {
  name('姓名', Icons.person),
  trackCount('曲目数量', Icons.playlist_play);

  const new(this.label, this.icon);

  @override
  final String label;
  @override
  final IconData icon;

  @override
  Comparator<ArtistInfo> get comparator => switch (this) {
    name => (a, b) => a.nameCollation.compareTo(b.nameCollation),
    trackCount => (a, b) => a.tracks.length.compareTo(b.tracks.length),
  };

  // /// 返回该专辑在当前排序依据下的分组键。
  // /// 不分组的排序依据返回 null。
  // String? groupSource(ArtistInfo m) => switch (this) {
  //   ArtistsSort.name => m.nameCollation.group,
  //   _ => null,
  // };
}

/// 返回排好序的新列表。
List<ArtistInfo> sortArtists(
  List<ArtistInfo> list,
  SortState<ArtistsSort> sortState,
) {
  // 不修改入参
  final result = [...list];

  switch (sortState.method) {
    case ArtistsSort.name:
      final keys = [
        ArtistsSort.name.comparator,
        (ArtistInfo a, ArtistInfo b) => a.id.compareTo(b.id),
      ];
      result.sort((a, b) {
        return compareChain<ArtistInfo>(a, b, keys, sortState.descending);
      });
    case ArtistsSort.trackCount:
      final keys = [
        ArtistsSort.trackCount.comparator,
        ArtistsSort.name.comparator,
        (ArtistInfo a, ArtistInfo b) => a.id.compareTo(b.id),
      ];
      result.sort((a, b) {
        return compareChain<ArtistInfo>(a, b, keys, sortState.descending);
      });
  }

  return result;
}
