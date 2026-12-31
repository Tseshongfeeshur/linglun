import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/processor/sort/tracks_sort/sort_tracks.dart';
import 'package:linglun/core/processor/sort/tracks_sort/tracks_sort_provider.dart';
import 'package:linglun/core/repositories/tracks_repo/models/track_info.dart';
import 'package:linglun/core/repositories/tracks_repo/tracks_provider.dart';
import 'package:linglun/core/repositories/tracks_stats_repo/tracks_stats_provider.dart';

// 数据 + 排序
final sortedTracksProvider = Provider.autoDispose<AsyncValue<List<TrackInfo>>>((
  ref,
) {
  final sortState = ref.watch(tracksSortProvider);
  final tracks = ref.watch(tracksProvider);
  final statBySourceKey = sortState.method == TracksSort.playCount
      ? ref.watch(tracksStatsProvider).value
      : null;

  return tracks.whenData(
    (data) => sortTracks(data, sortState, statBySourceKey),
  );
});

// 过滤 removed，供专辑页和艺术家页使用
final libraryTracksProvider = Provider<AsyncValue<List<TrackInfo>>>((ref) {
  final tracks = ref.watch(sortedTracksProvider);
  return tracks.whenData((data) => data.where((i) => !i.removed).toList());
});
