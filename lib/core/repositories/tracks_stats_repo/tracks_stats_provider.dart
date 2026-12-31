import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/database/database_provider.dart';
import 'package:linglun/core/repositories/tracks_stats_repo/models/track_stats.dart';
import 'package:linglun/core/repositories/tracks_stats_repo/tracks_stats_repo.dart';

// 与仓库通信
final tracksStatsRepoProvider = Provider<TracksStatsRepo>((ref) {
  final db = ref.watch(databaseProvider);
  return TracksStatsRepo(db);
});

/// 全局易变状态（含被标记 removed 的曲目）监听
final tracksStatsProvider = StreamProvider<Map<String, TrackStats>>(
  (ref) => ref.watch(tracksStatsRepoProvider).watchStats(),
);
