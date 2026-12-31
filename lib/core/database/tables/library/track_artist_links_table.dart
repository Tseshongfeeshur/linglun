import 'package:drift/drift.dart';
import 'package:linglun/core/database/tables/library/artists_table.dart';
import 'package:linglun/core/database/tables/library/tracks_table.dart';

@TableIndex(name: 'track_artists_artist_id', columns: {#artistId})
class TrackArtistLinksTable extends Table {
  IntColumn get trackId =>
      integer().references(TracksTable, #id, onDelete: KeyAction.cascade)();
  IntColumn get artistId => integer().references(ArtistsTable, #id)();

  /// 该艺术家在该曲目中排第几
  IntColumn get position => integer()();

  @override
  Set<Column<Object>>? get primaryKey => {trackId, artistId};
}
