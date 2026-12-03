import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/features/library/processer/sort/library_sort_state.dart';

class LibrarySortNotifier extends Notifier<LibrarySortState> {
  @override
  build() {
    // 默认按标题升序。
    return const LibrarySortState(LibrarySort.title, false);
  }

  void onChanged(LibrarySortState target) {
    state = target;
  }
}

final librarySortProvider =
    NotifierProvider<LibrarySortNotifier, LibrarySortState>(
      LibrarySortNotifier.new,
    );
