import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/features/library/processer/group/group_tracks.dart';
import 'package:linglun/features/library/processer/processed_tracks_provider.dart';
import 'package:linglun/features/library/selector/select_state.dart';

class _SelectNotifier extends Notifier<SelectState> {
  @override
  build() {
    return SelectState(selecting: false, selected: {});
  }

  void start() => state = SelectState(selecting: true, selected: {});

  void select(List<String> sourceKeys) {
    state = state.copyWith(selected: {...state.selected, ...sourceKeys});
  }

  void selectAll() {
    final loader = ref.read(processedTracksProvider);
    loader.whenData(
      (tracks) => select(
        tracks
            .whereType<TrackListItem>()
            .map((i) => i.track.sourceKey)
            .toList(),
      ),
    );
  }

  void remove(List<String> sourceKeys) {
    var selected = Set<String>.from(state.selected);
    selected.removeAll(sourceKeys);
    state = state.copyWith(selected: selected);
  }

  void removeAll() {
    final loader = ref.read(processedTracksProvider);
    loader.whenData(
      (tracks) => remove(
        tracks
            .whereType<TrackListItem>()
            .map((i) => i.track.sourceKey)
            .toList(),
      ),
    );
  }

  // 已经有更聪明优雅的实现了
  // void invertSelection() {
  //   final loader = ref.read(processedTracksProvider);
  //   loader.whenData((tracks) {
  //     final processed = tracks
  //         .whereType<TrackListItem>()
  //         .map((i) => i.track.sourceKey)
  //         .toSet();

  //     // toRemove 是选中项和可见项的交集，移除这部分
  //     final toRemove = Set<String>.from(processed).intersection(state.selected);

  //     // toSelect 是可见项和 toRemove 的差集，选中这部分
  //     final toSelect = Set<String>.from(processed);
  //     toSelect.removeAll(toRemove);

  //     state = state.copyWith(
  //       selected: {
  //         ...Set.from(state.selected)..removeAll(toRemove),
  //         ...toSelect,
  //       },
  //     );
  //   });
  // }

  void invertSelection() {
    final loader = ref.read(processedTracksProvider);
    loader.whenData((tracks) {
      final processed = tracks
          .whereType<TrackListItem>()
          .map((i) => i.track.sourceKey)
          .toSet();

      // 不可见的已选项（已选 − 可见）
      final hiddenSelected = Set<String>.from(state.selected)
        ..removeAll(processed);

      // 可见的未选项（可见 − 已选）
      final visibleUnselected = Set<String>.from(processed)
        ..removeAll(state.selected);

      state = state.copyWith(
        selected: {...hiddenSelected, ...visibleUnselected},
      );
    });
  }

  Set<String> done() {
    final result = state.selected;
    state = SelectState(selecting: false, selected: {});
    return result;
  }
}

final selectProvider = NotifierProvider<_SelectNotifier, SelectState>(
  _SelectNotifier.new,
);
