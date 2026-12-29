import 'dart:async';

import 'package:drift/drift.dart';
import 'package:linglun/core/database/database.dart';
import 'package:linglun/core/track_stats_repo/models/track_stats.dart';

class TrackStatsRepo {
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

  /// 从数据库读取易变状态表并组装，供 UI 读取
  Future<Map<String, TrackStats>> _loadStats() async {
    // 创建事务，保证读取过程中数据一致
    return await _db.transaction(() async {
      // 先读出易变状态表
      final statsRows = await _db.select(_db.tracksStatsTable).get();

      // 建立映射，便于通过曲目 sourceKey 取对应状态
      return {
        for (final i in statsRows)
          i.sourceKey:
              // 将数据库行转换为领域模型
              TrackStats(
                sourceKey: i.sourceKey,
                trackGainUpdated: i.trackGainUpdated,
                playCount: i.playCount,
              ),
      };
    });
  }

  /// 监听曲目及其关联表的任意变化，并重新组装领域模型。
  Stream<Map<String, TrackStats>> watchStats() {
    final controller = StreamController<Map<String, TrackStats>>();
    StreamSubscription<Set<TableUpdate>>? subscription;

    /// 标记当前正在加载
    var loading = false;

    /// 标记当前结果已过期，需要重新加载
    var dirty = false;

    var cancelled = false;

    Future<void> reload() async {
      dirty = true;
      if (loading) return; // 已经有人在干活，记一笔就走

      loading = true;
      while (dirty && !cancelled) {
        dirty = false; // 必须在加载之前清掉
        try {
          final result = await _loadStats();
          if (!cancelled) controller.add(result);
        } catch (e, st) {
          if (!cancelled) controller.addError(e, st);
        }
      }
      loading = false;
    }

    controller.onListen = () {
      // 先订阅，避免漏掉首次加载期间的修改
      subscription = _db
          .tableUpdates(
            TableUpdateQuery.onAllTables([
              _db.tracksTable,
              _db.artistsTable,
              _db.albumsTable,
              _db.trackArtistsTable,
            ]),
          )
          .listen((_) => reload(), onError: controller.addError);
      reload(); // 首次加载
    };

    controller.onCancel = () {
      cancelled = true;
      return subscription?.cancel();
    };

    return controller.stream;
  }
}
