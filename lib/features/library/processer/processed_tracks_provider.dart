import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/tracks_repo/tracks_provider.dart';
import 'package:linglun/features/library/processer/search/search_tracks.dart';
import 'package:linglun/features/library/processer/group/group_tracks.dart';
import 'package:linglun/features/library/processer/sort/sort_state.dart';
import 'package:linglun/features/library/processer/search/keyword_provider.dart';
import 'package:linglun/features/library/processer/sort/sort_provider.dart';

final processedTracksProvider =
    Provider.autoDispose<AsyncValue<List<TrackListItemType>>>((ref) {
      final sortState = ref.watch(sortProvider);
      final keyword = ref.watch(keywordProvider);
      return ref
          .watch(tracksProvider)
          .whenData(
            (data) => groupTracks(
              sortTracks(searchTracks(data, keyword), sortState),
              sortState,
            ),
          );
    });
