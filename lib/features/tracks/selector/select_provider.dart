import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/features/tracks/processor/group/group_tracks.dart';
import 'package:linglun/features/tracks/processor/processed_tracks_provider.dart';
import 'package:linglun/features/tracks/selector/select_state.dart';

class _SelectNotifier extends Notifier<SelectState> {
  @override
  build() {
    return SelectState(selecting: false, selected: {});
  }

  void start() => state = SelectState(selecting: true, selected: {});

  void select(List<String> sourceKeys) {
    state = state.copyWith(selected: {...state.selected, ...sourceKeys});
  }

  // TODO: [dup] selectAll/removeAll/invertSelection 以及 select_button 里“选
  //   中已移除项”都各写一遍 `whereType<TrackListItem>().map(sourceKey)` → 一
  //   个 _visibleKeys getter。
  void selectAll() {
    final tracks = ref.read(processedTracksProvider);
    tracks.whenData(
      (data) => select(
        data.whereType<TrackListItem>().map((i) => i.track.sourceKey).toList(),
      ),
    );
  }

  void remove(List<String> sourceKeys) {
    var selected = Set<String>.from(state.selected);
    selected.removeAll(sourceKeys);
    state = state.copyWith(selected: selected);
  }

  void removeAll() {
    final tracks = ref.read(processedTracksProvider);
    tracks.whenData(
      (data) => remove(
        data.whereType<TrackListItem>().map((i) => i.track.sourceKey).toList(),
      ),
    );
  }

  void invertSelection() {
    final tracks = ref.read(processedTracksProvider);
    tracks.whenData((data) {
      final processed = data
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

  // TODO: [naming] done() 既“退出多选”又“返回已选集合”，名字看不出返回值 →
  //   exit()；需要已选集合的调用方先读 state.selected。
  Set<String> done() {
    final result = state.selected;
    state = SelectState(selecting: false, selected: {});
    return result;
  }
}

final selectProvider = NotifierProvider<_SelectNotifier, SelectState>(
  _SelectNotifier.new,
);
