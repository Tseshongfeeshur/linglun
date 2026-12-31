import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/processor/sort/sort_notifier.dart';
import 'package:linglun/core/processor/sort/sort_state.dart';
import 'package:linglun/core/processor/sort/tracks_sort/sort_tracks.dart';

final tracksSortProvider =
    NotifierProvider<SortNotifier<TracksSort>, SortState<TracksSort>>(
      () => SortNotifier<TracksSort>(
        // 默认按标题升序。
        initial: const SortState<TracksSort>(
          values: TracksSort.values,
          method: TracksSort.title,
          descending: false,
        ),
      ),
    );
