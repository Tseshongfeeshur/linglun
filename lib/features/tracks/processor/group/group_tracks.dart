import 'package:linglun/core/processor/sort/sort_state.dart';
import 'package:linglun/core/processor/sort/tracks_sort/sort_tracks.dart';
import 'package:linglun/core/repositories/tracks_repo/models/track_info.dart';

sealed class TrackListItemType {}

class TrackListGroupHead extends TrackListItemType {
  final String group;
  final int index;
  final int count;

  new({required this.group, required this.index, required this.count});
}

class TrackListItem extends TrackListItemType {
  final TrackInfo track;

  new({required this.track});
}

/// 把已排好序的列表按分组键分成若干组
/// 同组元素在 sortedList 里要连续（由排序保证）
/// 返回的 List 保持原列表各组的先后顺序
List<TrackListItemType> groupTracks(
  List<TrackInfo> sortedList,
  SortState<TrackInfo, TracksSort> sortState,
) {
  // 若无须分组则直接组装列表并返回
  if (!sortState.method.shouldBeGrouped) {
    return sortedList.map((i) => TrackListItem(track: i)).toList();
  }

  // 分组
  final result = <TrackListItemType>[];
  var lastGroup = '';
  var lastGroupCount = 0;
  for (var i = 0; i < sortedList.length; i++) {
    final current = sortedList[i];

    final group = sortState.method.groupSource(current) ?? '#';
    // 如果到了下一组
    if (lastGroup != group) {
      // 先加组头
      result.add(
        TrackListGroupHead(group: group, index: i, count: lastGroupCount),
      );
      // 清空组头计数器
      lastGroupCount = 0;
      // 再加条目
    }
    result.add(TrackListItem(track: current));
    lastGroupCount++;
    lastGroup = group;
  }
  return result;
}
