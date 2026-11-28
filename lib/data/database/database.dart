import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:linglun/data/database/tables/library/albums.dart';
import 'package:linglun/data/database/tables/library/artists.dart';
import 'package:linglun/data/database/tables/library/playlist_tracks.dart';
import 'package:linglun/data/database/tables/library/playlists.dart';
import 'package:linglun/data/database/tables/library/track_artists.dart';
import 'package:linglun/data/database/tables/library/tracks.dart';
import 'package:linglun/data/database/tables/track_sources/sources.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    Tracks,
    Albums,
    Artists,
    TrackArtists,
    Playlists,
    PlaylistTracks,
    Sources,
  ],
)
class LinglunDatabase extends _$LinglunDatabase {
  new([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'linglun_db');
  }
}
