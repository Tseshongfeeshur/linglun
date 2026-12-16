import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/processor/sort/sort_notifier.dart';
import 'package:linglun/core/processor/sort/sort_state.dart';
import 'package:linglun/features/albums/processor/sort/sort_albums.dart';

final albumsSortProvider =
    NotifierProvider<SortNotifier<AlbumsSort>, SortState<AlbumsSort>>(
      () => SortNotifier<AlbumsSort>(
        // 默认按标题升序。
        initial: const SortState<AlbumsSort>(
          values: AlbumsSort.values,
          method: AlbumsSort.title,
          descending: false,
        ),
      ),
    );
