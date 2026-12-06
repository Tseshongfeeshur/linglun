import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/processor/sort/sort_state.dart';
import 'package:linglun/features/tracks/processor/sort/sort_tracks.dart';

class TracksSortNotifier extends Notifier<SortState<TracksSort>> {
  @override
  build() {
    // 默认按标题升序。
    return const SortState<TracksSort>(TracksSort.title, false);
  }

  void setSort(SortState<TracksSort> target) {
    state = target;
  }
}

final tracksSortProvider =
    NotifierProvider<TracksSortNotifier, SortState<TracksSort>>(
      TracksSortNotifier.new,
    );
