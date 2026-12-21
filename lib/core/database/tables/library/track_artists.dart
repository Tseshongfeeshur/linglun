import 'package:drift/drift.dart';
import 'package:linglun/core/database/tables/library/artists.dart';
import 'package:linglun/core/database/tables/library/tracks.dart';

@TableIndex(name: 'track_artists_artist_id', columns: {#artistId})
class TrackArtists extends Table {
  IntColumn get trackId =>
      integer().references(Tracks, #id, onDelete: KeyAction.cascade)();
  // TODO: [perf] 缺索引：孤儿清理按 artistId 查；主键 (trackId, artistId) 只
  //   对按 trackId 的查询有用。
  IntColumn get artistId => integer().references(Artists, #id)();

  /// 该艺术家在该曲目中排第几
  IntColumn get position => integer()();

  @override
  Set<Column<Object>>? get primaryKey => {trackId, artistId};
}
