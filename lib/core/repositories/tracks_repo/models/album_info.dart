import 'package:linglun/core/repositories/tracks_repo/models/track_info.dart';
import 'package:linglun/core/text/collation.dart';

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
