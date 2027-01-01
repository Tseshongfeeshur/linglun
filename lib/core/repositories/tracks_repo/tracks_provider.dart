import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/database/database_provider.dart';
import 'package:linglun/core/repositories/tracks_repo/models/track_info.dart';
import 'package:linglun/core/repositories/tracks_repo/tracks_repo.dart';

// 与仓库通信
final tracksRepoProvider = Provider<TracksRepo>((ref) {
  final db = ref.watch(databaseProvider);
  return TracksRepo(db);
});

/// 全局曲库（含被标记 removed 的曲目）监听
final tracksProvider = StreamProvider<List<TrackInfo>>(
  (ref) => ref.watch(tracksRepoProvider).watchTracks(),
);

// 过滤 removed，供专辑页和艺术家页使用
final libraryTracksProvider = Provider<AsyncValue<List<TrackInfo>>>((ref) {
  final tracks = ref.watch(tracksProvider);
  return tracks.whenData((data) => data.where((i) => !i.removed).toList());
});
