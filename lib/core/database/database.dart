import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:linglun/core/database/tables/library/albums_table.dart';
import 'package:linglun/core/database/tables/library/artists_table.dart';
import 'package:linglun/core/database/tables/library/playlist_entries_table.dart';
import 'package:linglun/core/database/tables/library/playlists_table.dart';
import 'package:linglun/core/database/tables/library/track_artist_links_table.dart';
import 'package:linglun/core/database/tables/library/tracks_table.dart';
import 'package:linglun/core/database/tables/library/tracks_stats_table.dart';
import 'package:linglun/core/database/tables/sources/sources_table.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    TracksTable,
    TracksStatsTable,
    AlbumsTable,
    ArtistsTable,
    TrackArtistLinksTable,
    PlaylistsTable,
    PlaylistEntriesTable,
    SourcesTable,
  ],
)
class LinglunDatabase extends _$LinglunDatabase {
  new([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  // TODO: [design] 加 trackNumber 等列之前先把迁移策略定下来：现在
  //   MigrationStrategy 只有 beforeOpen，没有 onUpgrade。趁没有用户数据，先用
  //   drift 的 schema 导出+迁移测试流程。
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
