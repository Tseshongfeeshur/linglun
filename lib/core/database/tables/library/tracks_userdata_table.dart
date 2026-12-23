import 'package:drift/drift.dart';
import 'package:linglun/core/database/tables/library/tracks_table.dart';

class TracksUserdataTable extends Table {
  // ====== 标识 ======
  IntColumn get id => integer().autoIncrement()();
  IntColumn get trackId => integer().unique().references(
    TracksTable,
    #id,
    onDelete: KeyAction.cascade,
  )();

  // ====== 用户数据 ======
  /// 该歌曲是否已把增益写回文件标签，重新解析会置 false。
  BoolColumn get trackGainUpdated => boolean()();
  IntColumn get playCount => integer()();

  /// 用户将歌曲添加进表的时间
  DateTimeColumn get addTime => dateTime()();
  BoolColumn get removed => boolean()();
}
