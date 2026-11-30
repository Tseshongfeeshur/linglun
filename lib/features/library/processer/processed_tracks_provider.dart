import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/tracks_repo/tracks_provider.dart';
import 'package:linglun/features/library/processer/filter/filter_tracks.dart';
import 'package:linglun/features/library/processer/group/group_tracks.dart';
import 'package:linglun/features/library/processer/process_provider.dart';
import 'package:linglun/features/library/processer/sort/sort_state.dart';

final processedTracksProvider =
    Provider.autoDispose<AsyncValue<List<TrackListItemType>>>((ref) {
      final processState = ref.watch(processProvider);
      return ref
          .watch(tracksProvider)
          .whenData(
            (data) => groupTracks(
              sortTracks(
                filterTracks(data, processState.keyword),
                processState.sortState,
              ),
              processState.sortState,
            ),
          );
    });
