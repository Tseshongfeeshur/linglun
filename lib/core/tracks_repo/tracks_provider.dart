import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/tracks_repo/track_info.dart';
import 'package:linglun/core/tracks_repo/tracks_repo.dart';
import 'package:linglun/core/database/database_provider.dart';

// 与仓库通信
final tracksRepoProvider = Provider<TracksRepo>((ref) {
  final db = ref.watch(databaseProvider);
  return TracksRepo(db);
});

/// 全局曲库（含被标记 removed 的曲目）监听
// TODO: [q2] 在它之上加 libraryTracksProvider（过滤 removed），albums/artists
//   从它派生；曲库页继续用全量。
final tracksProvider = StreamProvider<List<TrackInfo>>(
  (ref) => ref.watch(tracksRepoProvider).watchTracks(),
);
