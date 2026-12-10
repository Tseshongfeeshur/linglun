import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/processor/sort/sort_state.dart';
import 'package:linglun/features/albums/processor/sort/sort_albums.dart';

// TODO: [dup] 同 artists_sort_provider.dart，三份一样。
class AlbumsSortNotifier extends Notifier<SortState<AlbumsSort>> {
  @override
  build() {
    // 默认按标题升序。
    return const SortState<AlbumsSort>(AlbumsSort.title, false);
  }

  void setSort(SortState<AlbumsSort> target) {
    state = target;
  }
}

final albumsSortProvider =
    NotifierProvider<AlbumsSortNotifier, SortState<AlbumsSort>>(
      AlbumsSortNotifier.new,
    );
