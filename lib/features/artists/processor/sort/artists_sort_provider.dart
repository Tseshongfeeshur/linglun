import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/processor/sort/sort_notifier.dart';
import 'package:linglun/core/processor/sort/sort_state.dart';
import 'package:linglun/features/artists/processor/sort/sort_artists.dart';

final artistsSortProvider =
    NotifierProvider<SortNotifier<ArtistsSort>, SortState<ArtistsSort>>(
      () => SortNotifier<ArtistsSort>(
        // 默认按姓名升序。
        initial: const SortState<ArtistsSort>(
          values: ArtistsSort.values,
          method: ArtistsSort.name,
          descending: false,
        ),
      ),
    );
