import 'package:linglun/core/text/collation.dart';
import 'package:linglun/core/tracks_repo/track_info.dart';

class ArtistInfo {
  final int id;
  final String name;
  final Collation nameCollation;
  final String searchKey;
  final List<TrackInfo> tracks;

  new({
    required this.id,
    required this.name,
    required this.nameCollation,
    required this.searchKey,
    required this.tracks,
  });

  ArtistInfo addTrack(TrackInfo track) {
    return ArtistInfo(
      id: id,
      name: name,
      nameCollation: nameCollation,
      searchKey: searchKey,
      tracks: tracks..add(track),
    );
  }
}
