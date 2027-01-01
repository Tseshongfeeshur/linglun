import 'package:linglun/core/repositories/tracks_repo/models/track_info.dart';
import 'package:linglun/core/text/collation.dart';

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
    required List<TrackInfo> tracks,
  }) : tracks = List.unmodifiable(tracks);
}
