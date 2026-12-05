import 'package:linglun/core/processor/sort_option.dart';
import 'package:linglun/core/processor/sort_state.dart';
import 'package:linglun/core/text/collation_of.dart';
import 'package:material_ui/material_ui.dart';
import 'package:linglun/core/tracks_repo/track_info.dart';

/// 曲库的排序依据。shouldBeGrouped 为 true 的前三项会按首字母分组
/// （并显示分组头和字母索引栏），其余按数值/路径排序，不分组。
enum TracksSort implements SortOption {
  title('标题', Icons.title, true),
  artists('艺术家', Icons.person, true),
  album('专辑', Icons.album, true),

  sourceKey('文件路径', Icons.folder_copy, false),

  sizeBytes('文件体积', Icons.storage, false),
  durationMs('时长', Icons.timer, false),
  playCount('播放次数', Icons.play_circle, false),
  addTime('扫描时间', Icons.add, false),
  editTime('编辑时间', Icons.edit, false);

  const new(this.label, this.icon, this.shouldBeGrouped);

  @override
  final String label;
  @override
  final IconData icon;
  final bool shouldBeGrouped;

  /// 返回该曲目在当前排序依据下的分组键（TextKey.group），歌手只取第一位。
  /// 不分组的排序依据返回 null。
  String? groupSource(TrackInfo m) => switch (this) {
    TracksSort.title => m.titleCollation.group,
    TracksSort.artists => m.artistCollations.first.group,
    TracksSort.album => m.albumCollation.group,
    _ => null,
  };
}

/// 返回排好序的新列表（不修改入参）。
// TODO: Dart 的 List.sort 不保证稳定。按艺术家/专辑/播放次数/时长等排序时
// 会有大量"相等"的项，它们的相对顺序不确定，重新排序后可能乱跳。
// 建议给每种排序加二级、三级键（例如 艺术家 → 专辑 → 标题 → sourceKey）。
List<TrackInfo> sortTracks(
  List<TrackInfo> list,
  SortState<TracksSort> sortState,
) {
  final result = [...list];
  switch (sortState.method) {
    case TracksSort.title:
      result.sort(
        (a, b) => compareCollations(a.titleCollation, b.titleCollation),
      );
    case TracksSort.artists:
      result.sort(
        (a, b) => compareCollations(
          a.artistCollations.first,
          b.artistCollations.first,
        ),
      );
    case TracksSort.album:
      result.sort(
        (a, b) => compareCollations(a.albumCollation, b.albumCollation),
      );

    case TracksSort.sourceKey:
      result.sort((a, b) => a.sourceKey.compareTo(b.sourceKey));

    case TracksSort.sizeBytes:
      result.sort((a, b) => a.sizeBytes.compareTo(b.sizeBytes));
    case TracksSort.durationMs:
      result.sort((a, b) => a.durationMs.compareTo(b.durationMs));
    case TracksSort.playCount:
      result.sort((a, b) => a.playCount.compareTo(b.playCount));
    case TracksSort.addTime:
      result.sort((a, b) => a.addTime.compareTo(b.addTime));
    case TracksSort.editTime:
      result.sort((a, b) => a.editTime.compareTo(b.editTime));
  }

  return sortState.descending ? result.reversed.toList() : result;
}
