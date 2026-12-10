import 'package:linglun/core/processor/sort/sort_option.dart';
import 'package:linglun/core/processor/sort/sort_state.dart';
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

  // TODO: [doc] TextKey 是旧名，现在是 Collation。
  /// 返回该曲目在当前排序依据下的分组键（TextKey.group），歌手只取第一位。
  /// 不分组的排序依据返回 null。
  String? groupSource(TrackInfo m) => switch (this) {
    TracksSort.title => m.titleCollation.group,
    // TODO: [design] `.first` 依赖“列表非空”的隐含约定，见 track_info.dart。
    TracksSort.artists => m.artistCollations.first.group,
    TracksSort.album => m.albumCollation.group,
    _ => null,
  };
}

/// 返回排好序的新列表（不修改入参）。
List<TrackInfo> sortTracks(
  List<TrackInfo> list,
  SortState<TracksSort> sortState,
) {
  final result = [...list];

  // Dart 的 List.sort 不保证稳定。按艺术家/专辑/播放次数/时长等排序时会有大量相等
  // 项，它们的相对顺序不确定，重新排序后可能乱跳。加二级、三级键避免此问题。
  // TODO: [dup] 三个 sort_*.dart 都是“逐级比较，不为 0 就返回”的梯子 → 一个链
  //   式比较器 helper：compareChain([cmp1, cmp2, ...])。
  int titleSort(TrackInfo a, TrackInfo b) =>
      compareCollations(a.titleCollation, b.titleCollation);
  int artistSort(TrackInfo a, TrackInfo b) =>
      compareCollations(a.artistCollations.first, b.artistCollations.first);
  int albumSort(TrackInfo a, TrackInfo b) =>
      compareCollations(a.albumCollation, b.albumCollation);
  int sourceKeySort(TrackInfo a, TrackInfo b) =>
      a.sourceKey.compareTo(b.sourceKey);

  switch (sortState.method) {
    case TracksSort.title:
      result.sort((a, b) {
        final title = titleSort(a, b);
        if (title != 0) return title;
        final artists = artistSort(a, b);
        if (artists != 0) return artists;
        final album = albumSort(a, b);
        if (album != 0) return album;
        return sourceKeySort(a, b);
      });
    case TracksSort.artists:
      result.sort((a, b) {
        final artists = artistSort(a, b);
        if (artists != 0) return artists;
        final album = albumSort(a, b);
        if (album != 0) return album;
        final title = titleSort(a, b);
        if (title != 0) return title;
        return sourceKeySort(a, b);
      });
    case TracksSort.album:
      result.sort((a, b) {
        final album = albumSort(a, b);
        if (album != 0) return album;
        final artists = artistSort(a, b);
        if (artists != 0) return artists;
        final title = titleSort(a, b);
        if (title != 0) return title;
        return sourceKeySort(a, b);
      });

    case TracksSort.sourceKey:
      result.sort((a, b) => sourceKeySort(a, b));

    case TracksSort.sizeBytes:
      result.sort((a, b) {
        final sort = a.sizeBytes.compareTo(b.sizeBytes);
        if (sort != 0) return sort;
        return sourceKeySort(a, b);
      });
    case TracksSort.durationMs:
      result.sort((a, b) {
        final sort = a.durationMs.compareTo(b.durationMs);
        if (sort != 0) return sort;
        return sourceKeySort(a, b);
      });
    case TracksSort.playCount:
      result.sort((a, b) {
        final sort = a.playCount.compareTo(b.playCount);
        if (sort != 0) return sort;
        return sourceKeySort(a, b);
      });
    case TracksSort.addTime:
      result.sort((a, b) {
        final sort = a.addTime.compareTo(b.addTime);
        if (sort != 0) return sort;
        return sourceKeySort(a, b);
      });
    case TracksSort.editTime:
      result.sort((a, b) {
        final sort = a.editTime.compareTo(b.editTime);
        if (sort != 0) return sort;
        return sourceKeySort(a, b);
      });
  }

  return sortState.descending ? result.reversed.toList() : result;
}
