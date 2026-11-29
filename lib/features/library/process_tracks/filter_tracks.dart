import 'package:linglun/core/text/collation_of.dart';
import 'package:linglun/core/tracks_repo/track_info.dart';

List<TrackInfo> filterTracks(List<TrackInfo> list, String keyword) {
  // 未搜索不过滤
  if (keyword.isEmpty) return list;

  final result = list
      .where(
        (i) =>
            i.title.contains(keyword) |
            i.titleCollation.sort.contains(keyword) |
            i.artists.join(' ').contains(keyword) |
            i.artists
                .map((i) => collationOf(i).sort)
                .join(' ')
                .contains(keyword) |
            (i.album?.contains(keyword) ?? false) |
            i.albumCollation.sort.contains(keyword),
      )
      .toList();
  return result;
}
