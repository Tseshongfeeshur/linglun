import 'package:linglun/core/text/collation.dart';
import 'package:linglun/core/tracks_repo/track_info.dart';

// TODO: 另外 AlbumInfo 在 core/tracks_repo，ArtistInfo 在 features/artists，位
// 置不一致；它们是“由曲目派生的视图模型”，不属于 repo。
class AlbumInfo {
  final String title;
  final Collation titleCollation;
  final String? artist;
  final Collation artistCollation;
  final String albumKey;
  final String searchKey;
  final Duration duration;
  final List<TrackInfo> tracks;

  new({
    required this.title,
    required this.titleCollation,
    this.artist,
    required this.artistCollation,
    required this.albumKey,
    required this.searchKey,
    required this.duration,
    // 在构造函数中使列表不可变
    required List<TrackInfo> tracks,
  }) : tracks = List.unmodifiable(tracks);
}
