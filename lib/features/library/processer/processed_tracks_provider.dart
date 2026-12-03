import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/tracks_repo/tracks_provider.dart';
import 'package:linglun/features/library/processer/search/search_tracks.dart';
import 'package:linglun/features/library/processer/group/group_tracks.dart';
import 'package:linglun/features/library/processer/sort/library_sort_state.dart';
import 'package:linglun/features/library/processer/search/library_keyword_provider.dart';
import 'package:linglun/features/library/processer/sort/library_sort_provider.dart';

final processedTracksProvider =
    Provider.autoDispose<AsyncValue<List<TrackListItemType>>>((ref) {
      final sortState = ref.watch(librarySortProvider);
      final keyword = ref.watch(libraryKeywordProvider);
      return ref
          .watch(tracksProvider)
          .whenData(
            (data) => groupTracks(
              sortTracks(searchTracks(data, keyword), sortState),
              sortState,
            ),
          );
    });
