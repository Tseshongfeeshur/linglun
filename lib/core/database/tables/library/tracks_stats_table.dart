import 'package:drift/drift.dart';
import 'package:linglun/core/database/tables/library/tracks_table.dart';

class TracksStatsTable extends Table {
  // ====== 标识 ======
  IntColumn get id => integer().autoIncrement()();
  TextColumn get sourceKey => text().unique().references(
    TracksTable,
    #sourceKey,
    onDelete: KeyAction.cascade,
  )();

  // ====== 用户数据 ======
  /// 该歌曲是否已把增益写回文件标签，重新解析会置 false。
  BoolColumn get trackGainUpdated => boolean()();
  IntColumn get playCount => integer()();
}
