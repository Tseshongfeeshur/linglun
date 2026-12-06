import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/processor/search/search_in_keys.dart';
import 'package:linglun/core/tracks_repo/tracks_provider.dart';
import 'package:linglun/features/tracks/processor/group/group_tracks.dart';
import 'package:linglun/features/tracks/processor/sort/sort_tracks.dart';
import 'package:linglun/features/tracks/processor/search/tracks_keyword_provider.dart';
import 'package:linglun/features/tracks/processor/sort/tracks_sort_provider.dart';

final processedTracksProvider =
    Provider.autoDispose<AsyncValue<List<TrackListItemType>>>((ref) {
      final sortState = ref.watch(tracksSortProvider);
      final keyword = ref.watch(tracksKeywordProvider);
      return ref.watch(tracksProvider).whenData((data) {
        final indexes = searchInKeys(
          data.map((d) => d.searchKey).toList(),
          keyword,
        );
        return groupTracks(
          sortTracks([for (final i in indexes) data[i]], sortState),
          sortState,
        );
      });
    });
