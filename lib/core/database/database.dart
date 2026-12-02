import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:linglun/core/database/tables/library/albums.dart';
import 'package:linglun/core/database/tables/library/artists.dart';
import 'package:linglun/core/database/tables/library/playlist_tracks.dart';
import 'package:linglun/core/database/tables/library/playlists.dart';
import 'package:linglun/core/database/tables/library/track_artists.dart';
import 'package:linglun/core/database/tables/library/tracks.dart';
import 'package:linglun/core/database/tables/sources/sources.dart';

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

  // 外键约束
  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      // 必须每次打开连接都执行，SQLite 不会记住这个设置
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
