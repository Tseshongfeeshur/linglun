import 'package:linglun/core/processor/sort/sort_state.dart';
import 'package:linglun/core/tracks_repo/track_info.dart';
import 'package:linglun/features/tracks/processor/sort/sort_tracks.dart';

sealed class TrackListItemType {}

class TrackListGroupHead extends TrackListItemType {
  final String group;
  final int index;

  new({required this.group, required this.index});
}

class TrackListItem extends TrackListItemType {
  final TrackInfo track;

  new({required this.track});
}

/// 把已排好序的列表按分组键切成若干组。要求同组元素在 sortedList 里连续
// TODO: [doc] 返回的是 List，不是 Map，注释过时。
/// （排序保证了这一点）。返回的 Map 保持插入顺序，也就是各组在列表里的先后。
List<TrackListItemType> groupTracks(
  List<TrackInfo> sortedList,
  SortState<TracksSort> sortState,
) {
  var result = <TrackListItemType>[
    for (final t in sortedList) TrackListItem(track: t),
  ];
  if (!sortState.method.shouldBeGrouped) {
    return result;
  }
  var lastGroup = '';
  for (var i = 0; i < result.length; i++) {
    final current = result[i];
    if (current is! TrackListItem) continue;

    final group = sortState.method.groupSource(current.track) ?? '#';
    if (lastGroup == group) continue;

    // TODO: [perf] 在循环里 insert，每次都搬动后面所有元素，O(组数×n)。一趟扫
    //   描往新 List 里 add(head)/add(item) 即 O(n)；顺便把组头 (group, index,
    //   曲目数) 收集起来一起返回，字母栏就不用自己再扫（见
    //   letter_index_rail_slot.dart）。
    result.insert(i, TrackListGroupHead(group: group, index: i));
    i++;
    lastGroup = group;
  }
  return result;
}
