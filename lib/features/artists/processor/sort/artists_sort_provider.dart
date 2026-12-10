import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/processor/sort/sort_state.dart';
import 'package:linglun/features/artists/processor/sort/sort_artists.dart';

// TODO: [dup] 三个页面的排序 Notifier 除枚举类型外完全一样 → 一个泛型
//   SortNotifier<T extends SortOption>（构造时传默认值），三个 provider 各自
//   实例化即可。
class ArtistsSortNotifier extends Notifier<SortState<ArtistsSort>> {
  @override
  build() {
    // TODO: [doc] 复制粘贴遗留：艺术家排序依据是姓名，不是标题。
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
