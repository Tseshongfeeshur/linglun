import 'dart:async';

import 'package:drift/drift.dart';
import 'package:linglun/core/database/database.dart';
import 'package:linglun/core/repositories/tracks_stats_repo/models/track_stats.dart';

class TracksStatsRepo {
  final LinglunDatabase _db;
  new(this._db);

  // 播放次数自增
  Future<void> incrementPlayCount(String sourceKey) async {
    // 创建事务
    await _db.transaction(() async {
      // 从易变状态表中按 sourceKey select 出旧状态
      final original = await (_db.select(
        _db.tracksStatsTable,
      )..where((tbl) => tbl.sourceKey.equals(sourceKey))).getSingleOrNull();

      // 基本不可能找不到，但要处理一下
      if (original == null) return;

      // 执行更新
      await (_db.update(
        _db.tracksStatsTable,
      )..where((tbl) => tbl.sourceKey.equals(sourceKey))).write(
        TracksStatsTableCompanion(playCount: Value(original.playCount + 1)),
      );
    });
  }

  /// 确保曲目增益已被写入文件
  Future<void> ensuredTrackGainUpdated(String sourceKey) async {
    // 执行更新
    await (_db.update(_db.tracksStatsTable)
          ..where((tbl) => tbl.sourceKey.equals(sourceKey)))
        .write(const TracksStatsTableCompanion(trackGainUpdated: Value(true)));
  }

  // 监听曲目易变状态表，供 UI 读取
  Stream<Map<String, TrackStats>> watchStats() {
    return _db.select(_db.tracksStatsTable).watch().map((rows) {
      return {
        for (final i in rows)
          i.sourceKey: TrackStats(
            sourceKey: i.sourceKey,
            trackGainUpdated: i.trackGainUpdated,
            playCount: i.playCount,
          ),
      };
    });
  }
}
