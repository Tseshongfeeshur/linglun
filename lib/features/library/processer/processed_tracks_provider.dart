import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/tracks_repo/tracks_provider.dart';
import 'package:linglun/features/library/processer/filter/filter_tracks.dart';
import 'package:linglun/features/library/processer/group/group_tracks.dart';
import 'package:linglun/features/library/processer/sort/sort_state.dart';

class ProcessConfig {
  final SortState sortConfig;
  final String keyword;

  new({required this.sortConfig, required this.keyword});

  @override
  bool operator ==(Object other) {
    return other is ProcessConfig &&
        sortConfig == other.sortConfig &&
        keyword == other.keyword;
  }

  @override
  int get hashCode => Object.hash(sortConfig, keyword);
}

final processedTracksProvider = Provider.autoDispose
    .family<AsyncValue<List<TrackListItemType>>, ProcessConfig>((
      ref,
      processConfig,
    ) {
      return ref
          .watch(tracksProvider)
          .whenData(
            (data) => groupTracks(
              sortTracks(
                filterTracks(data, processConfig.keyword),
                processConfig.sortConfig,
              ),
              processConfig.sortConfig,
            ),
          );
    });
