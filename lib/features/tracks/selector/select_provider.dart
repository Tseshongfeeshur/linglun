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

  void select(Iterable<String> sourceKeys) {
    state = state.copyWith(selected: {...state.selected, ...sourceKeys});
  }

  void selectAll() {
    select(_visibleKeys);
  }

  void remove(Iterable<String> sourceKeys) {
    final selected = Set<String>.from(state.selected)..removeAll(sourceKeys);
    state = state.copyWith(selected: selected);
  }

  void removeAll() {
    remove(_visibleKeys);
  }

  void invertSelection() {
    final visibleKeys = _visibleKeys;
    // 不可见的已选项（已选 − 可见）
    final hiddenSelected = Set<String>.from(state.selected)
      ..removeAll(visibleKeys);

    // 可见的未选项（可见 − 已选）
    final visibleUnselected = visibleKeys..removeAll(state.selected);

    state = state.copyWith(selected: {...hiddenSelected, ...visibleUnselected});
  }

  /// 当前处理结果中显示的曲目。
  ///
  /// processedTracksProvider 还没有数据时，视为空集合。
  Iterable<TrackListItem> get _visibleItems {
    final tracks = ref.read(processedTracksProvider);

    return tracks.maybeWhen(
      data: (data) => data.whereType<TrackListItem>(),
      orElse: () => const <TrackListItem>[],
    );
  }

  /// 当前可见曲目的 sourceKey。
  Set<String> get _visibleKeys =>
      _visibleItems.map((item) => item.track.sourceKey).toSet();

  /// 选中当前可见且已被移除的曲目。
  void selectVisibleRemoved() {
    select(
      _visibleItems
          .where((item) => item.track.removed)
          .map((item) => item.track.sourceKey)
          .toList(),
    );
  }

  void exit() {
    state = SelectState(selecting: false, selected: {});
  }
}

final selectProvider = NotifierProvider<_SelectNotifier, SelectState>(
  _SelectNotifier.new,
);
