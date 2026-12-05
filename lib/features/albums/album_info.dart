import 'package:linglun/core/text/collation.dart';
import 'package:linglun/core/tracks_repo/track_info.dart';

class AlbumInfo {
  String title;
  Collation titleCollation;
  String? artist;
  Collation artistCollation;
  String albumKey;
  List<TrackInfo> tracks;

  new({
    required this.title,
    required this.titleCollation,
    this.artist,
    required this.artistCollation,
    required this.albumKey,
    required this.tracks,
  });
}
