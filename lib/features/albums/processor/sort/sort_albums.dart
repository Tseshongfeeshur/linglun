import 'package:linglun/core/processor/sort/compare_chain.dart';
import 'package:linglun/core/processor/sort/sort_option.dart';
import 'package:linglun/core/processor/sort/sort_state.dart';
import 'package:linglun/core/tracks_repo/album_info.dart';
import 'package:material_ui/material_ui.dart';

/// 专辑列表的排序依据。
enum AlbumsSort implements SortOption<AlbumInfo> {
  title('专辑标题', Icons.title),
  artist('专辑艺术家', Icons.person),
  trackCount('曲目数量', Icons.playlist_play),
  durationMs('总时长', Icons.timer);

  const new(this.label, this.icon);

  @override
  final String label;
  @override
  final IconData icon;

  @override
  Comparator<AlbumInfo> get comparator => switch (this) {
    title => (a, b) => a.titleCollation.compareTo(b.titleCollation),
    artist => (a, b) => a.artistCollation.compareTo(b.artistCollation),
    trackCount => (a, b) => a.tracks.length.compareTo(b.tracks.length),
    durationMs => (a, b) => a.durationMs.compareTo(b.durationMs),
  };

  // /// 返回该专辑在当前排序依据下的分组键。
  // /// 不分组的排序依据返回 null。
  // String? groupSource(AlbumInfo m) => switch (this) {
  //   AlbumsSort.title => m.titleCollation.group,
  //   AlbumsSort.artist => m.artistCollation.group,
  //   _ => null,
  // };
}

/// 返回排好序的新列表。
List<AlbumInfo> sortAlbums(
  List<AlbumInfo> list,
  SortState<AlbumsSort> sortState,
) {
  // 不修改入参
  final result = [...list];

  switch (sortState.method) {
    case AlbumsSort.title:
      final comparators = [
        AlbumsSort.title.comparator,
        AlbumsSort.artist.comparator,
        (AlbumInfo a, AlbumInfo b) => a.albumKey.compareTo(b.albumKey),
      ];
      result.sort(
        (a, b) =>
            compareChain<AlbumInfo>(a, b, comparators, sortState.descending),
      );
    case AlbumsSort.artist:
      final comparators = [
        AlbumsSort.artist.comparator,
        AlbumsSort.title.comparator,
        (AlbumInfo a, AlbumInfo b) => a.albumKey.compareTo(b.albumKey),
      ];
      result.sort(
        (a, b) =>
            compareChain<AlbumInfo>(a, b, comparators, sortState.descending),
      );
    case AlbumsSort.trackCount:
      final comparators = [
        AlbumsSort.trackCount.comparator,
        AlbumsSort.title.comparator,
        AlbumsSort.artist.comparator,
        (AlbumInfo a, AlbumInfo b) => a.albumKey.compareTo(b.albumKey),
      ];
      result.sort(
        (a, b) =>
            compareChain<AlbumInfo>(a, b, comparators, sortState.descending),
      );
    case AlbumsSort.durationMs:
      final comparators = [
        AlbumsSort.durationMs.comparator,
        AlbumsSort.title.comparator,
        AlbumsSort.artist.comparator,
        (AlbumInfo a, AlbumInfo b) => a.albumKey.compareTo(b.albumKey),
      ];
      result.sort(
        (a, b) =>
            compareChain<AlbumInfo>(a, b, comparators, sortState.descending),
      );
  }

  return result;
}
