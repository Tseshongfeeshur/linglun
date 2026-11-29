import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/features/library/process_tracks/sort_tracks.dart';

class _SortNotifier extends Notifier<SortConfig> {
  @override
  build() {
    // 默认按标题升序。
    return const SortConfig(TrackSort.title, false);
  }

  void onChanged(SortConfig target) {
    state = target;
  }
}

final sortProvider = NotifierProvider<_SortNotifier, SortConfig>(
  _SortNotifier.new,
);
