import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/processor/search/search_in_keys.dart';
import 'package:linglun/core/repositories/tracks_repo/models/track_info.dart';
import 'package:linglun/core/repositories/tracks_repo/tracks_provider.dart';
import 'package:linglun/core/repositories/tracks_stats_repo/tracks_stats_provider.dart';
import 'package:linglun/features/tracks/processor/group/group_tracks.dart';
import 'package:linglun/features/tracks/processor/search/tracks_keyword_provider.dart';
import 'package:linglun/features/tracks/processor/sort/sort_tracks.dart';
import 'package:linglun/features/tracks/processor/sort/tracks_sort_provider.dart';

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

// 过滤 + 分组（过滤不改变相对顺序，因此先排序）
final processedTracksProvider =
    Provider.autoDispose<AsyncValue<List<TrackListItemType>>>((ref) {
      final sorted = ref.watch(sortedTracksProvider);
      final sortState = ref.watch(tracksSortProvider);
      final keyword = ref.watch(tracksKeywordProvider);
      return sorted.whenData(
        (data) => groupTracks(
          filterByKeyword(data, (i) => i.searchKey, keyword),
          sortState,
        ),
      );
    });
