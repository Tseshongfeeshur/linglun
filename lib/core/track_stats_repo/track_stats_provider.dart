import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/database/database_provider.dart';
import 'package:linglun/core/track_stats_repo/models/track_stats.dart';
import 'package:linglun/core/track_stats_repo/track_stats_repo.dart';

// 与仓库通信
final tracksStatsRepoProvider = Provider<TrackStatsRepo>((ref) {
  final db = ref.watch(databaseProvider);
  return TrackStatsRepo(db);
});

/// 全局易变状态（含被标记 removed 的曲目）监听
final tracksStatsProvider = StreamProvider<Map<String, TrackStats>>(
  (ref) => ref.watch(tracksStatsRepoProvider).watchStats(),
);
