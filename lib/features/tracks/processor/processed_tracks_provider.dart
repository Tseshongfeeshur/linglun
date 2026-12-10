import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/processor/search/search_in_keys.dart';
import 'package:linglun/core/tracks_repo/tracks_provider.dart';
import 'package:linglun/features/tracks/processor/group/group_tracks.dart';
import 'package:linglun/features/tracks/processor/sort/sort_tracks.dart';
import 'package:linglun/features/tracks/processor/search/tracks_keyword_provider.dart';
import 'package:linglun/features/tracks/processor/sort/tracks_sort_provider.dart';

// TODO: [perf] 先搜索再排序：每次关键词变化都重排整个曲库。拆成 sortedTracks
//   （数据+排序依据）→ processedTracks（过滤+分组）：过滤不改变相对顺序。
//   albums/artists 同理。
final processedTracksProvider =
    Provider.autoDispose<AsyncValue<List<TrackListItemType>>>((ref) {
      final sortState = ref.watch(tracksSortProvider);
      final keyword = ref.watch(tracksKeywordProvider);
      return ref.watch(tracksProvider).whenData((data) {
        final indexes = searchInKeys(
          // TODO: [perf] 临时 List，见 search_in_keys.dart。
          data.map((d) => d.searchKey).toList(),
          keyword,
        );
        return groupTracks(
          sortTracks([for (final i in indexes) data[i]], sortState),
          sortState,
        );
      });
    });
