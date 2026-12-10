import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/processor/sort/sort_state.dart';
import 'package:linglun/features/artists/processor/sort/sort_artists.dart';

class ArtistsSortNotifier extends Notifier<SortState<ArtistsSort>> {
  @override
  build() {
    // 默认按标题升序。
    return const SortState<ArtistsSort>(ArtistsSort.title, false);
  }

  void setSort(SortState<ArtistsSort> target) {
    state = target;
  }
}

final artistsSortProvider =
    NotifierProvider<ArtistsSortNotifier, SortState<ArtistsSort>>(
      ArtistsSortNotifier.new,
    );
