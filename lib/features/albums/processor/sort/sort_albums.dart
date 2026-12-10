import 'package:linglun/core/processor/sort/sort_option.dart';
import 'package:linglun/core/processor/sort/sort_state.dart';
import 'package:linglun/core/text/collation_of.dart';
import 'package:linglun/core/tracks_repo/album_info.dart';
import 'package:material_ui/material_ui.dart';

/// 专辑列表的排序依据。
enum AlbumsSort implements SortOption {
  title('专辑标题', Icons.title),
  artist('专辑艺术家', Icons.person),
  trackCount('曲目数量', Icons.playlist_play),
  durationMs('总时长', Icons.timer);

  const new(this.label, this.icon);

  @override
  final String label;
  @override
  final IconData icon;

  /// 返回该专辑在当前排序依据下的分组键。
  /// 不分组的排序依据返回 null。
  String? groupSource(AlbumInfo m) => switch (this) {
    AlbumsSort.title => m.titleCollation.group,
    AlbumsSort.artist => m.artistCollation.group,
    _ => null,
  };
}

/// 返回排好序的新列表（不修改入参）。
List<AlbumInfo> sortAlbums(
  List<AlbumInfo> list,
  SortState<AlbumsSort> sortState,
) {
  final result = [...list];

  int titleSort(AlbumInfo a, AlbumInfo b) =>
      compareCollations(a.titleCollation, b.titleCollation);
  int artistSort(AlbumInfo a, AlbumInfo b) =>
      compareCollations(a.artistCollation, b.artistCollation);
  int albumKeySort(AlbumInfo a, AlbumInfo b) =>
      a.albumKey.compareTo(b.albumKey);

  switch (sortState.method) {
    case AlbumsSort.title:
      result.sort((a, b) {
        final title = titleSort(a, b);
        if (title != 0) return title;
        final artist = artistSort(a, b);
        if (artist != 0) return artist;
        return albumKeySort(a, b);
      });
    case AlbumsSort.artist:
      result.sort((a, b) {
        final artist = artistSort(a, b);
        if (artist != 0) return artist;
        final title = titleSort(a, b);
        if (title != 0) return title;
        return albumKeySort(a, b);
      });
    case AlbumsSort.trackCount:
      result.sort((a, b) {
        final trackCount = a.tracks.length.compareTo(b.tracks.length);
        if (trackCount != 0) return trackCount;
        final title = titleSort(a, b);
        if (title != 0) return title;
        final artist = artistSort(a, b);
        if (artist != 0) return artist;
        return albumKeySort(a, b);
      });
    case AlbumsSort.durationMs:
      result.sort((a, b) {
        final durationMs = a.durationMs.compareTo(b.durationMs);
        if (durationMs != 0) return durationMs;
        final title = titleSort(a, b);
        if (title != 0) return title;
        final artist = artistSort(a, b);
        if (artist != 0) return artist;
        return albumKeySort(a, b);
      });
  }

  return sortState.descending ? result.reversed.toList() : result;
}
