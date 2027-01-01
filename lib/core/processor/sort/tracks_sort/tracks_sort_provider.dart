import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/processor/sort/sort_notifier.dart';
import 'package:linglun/core/processor/sort/sort_state.dart';
import 'package:linglun/core/processor/sort/tracks_sort/sort_tracks.dart';
import 'package:linglun/core/repositories/tracks_repo/models/track_info.dart';

final tracksSortProvider =
    NotifierProvider<
      SortNotifier<TrackInfo, TracksSort>,
      SortState<TrackInfo, TracksSort>
    >(
      () => SortNotifier<TrackInfo, TracksSort>(
        // 默认按标题升序。
        initial: const SortState<TrackInfo, TracksSort>(
          values: TracksSort.values,
          method: TracksSort.title,
          descending: false,
        ),
      ),
    );
