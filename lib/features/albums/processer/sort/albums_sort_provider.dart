import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/features/albums/processer/sort/albums_sort_state.dart';

class AlbumsSortNotifier extends Notifier<AlbumsSortState> {
  @override
  build() {
    // 默认按标题升序。
    return const AlbumsSortState(AlbumsSort.title, false);
  }

  void onChanged(AlbumsSortState target) {
    state = target;
  }
}

final albumsSortProvider =
    NotifierProvider<AlbumsSortNotifier, AlbumsSortState>(
      AlbumsSortNotifier.new,
    );
