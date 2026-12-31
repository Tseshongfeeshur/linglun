import 'package:drift/drift.dart';
import 'package:linglun/core/database/tables/library/playlists_table.dart';
import 'package:linglun/core/database/tables/library/tracks_table.dart';

class PlaylistEntriesTable extends Table {
  IntColumn get playlistId =>
      integer().references(PlaylistsTable, #id, onDelete: KeyAction.cascade)();
  IntColumn get trackId =>
      integer().references(TracksTable, #id, onDelete: KeyAction.cascade)();

  /// 该曲目在该歌单中排第几
  IntColumn get position => integer()();

  @override
  Set<Column<Object>>? get primaryKey => {playlistId, trackId};
}
