import 'package:linglun/core/processor/sort/compare_chain.dart';
import 'package:linglun/core/processor/sort/sort_option.dart';
import 'package:linglun/core/processor/sort/sort_state.dart';
import 'package:linglun/core/repositories/tracks_repo/models/track_info.dart';
import 'package:linglun/core/repositories/tracks_stats_repo/models/track_stats.dart';
import 'package:material_ui/material_ui.dart';

/// 曲库的排序依据。shouldBeGrouped 为 true 的前三项会按首字母分组
/// （并显示分组头和字母索引栏），其余按数值/路径排序，不分组。
enum TracksSort implements SortOption<TrackInfo> {
  title('标题', Icons.title, true),
  artists('艺术家', Icons.person, true),
  album('专辑', Icons.album, true),

  sourceKey('文件路径', Icons.folder_copy, false),

  sizeBytes('文件体积', Icons.storage, false),
  duration('时长', Icons.timer, false),
  playCount('播放次数', Icons.play_circle, false),
  addTime('扫描时间', Icons.add, false),
  editTime('编辑时间', Icons.edit, false);

  const new(this.label, this.icon, this.shouldBeGrouped);

  @override
  final String label;
  @override
  final IconData icon;
  final bool shouldBeGrouped;

  @override
  Comparator<TrackInfo> get comparator => switch (this) {
    title => (a, b) => a.titleCollation.compareTo(b.titleCollation),
    artists => (a, b) => a.primaryArtistCollation.compareTo(
      b.primaryArtistCollation,
    ),
    album => (a, b) => a.albumCollation.compareTo(b.albumCollation),
    sourceKey => (a, b) => a.sourceKey.compareTo(b.sourceKey),
    sizeBytes => (a, b) => a.sizeBytes.compareTo(b.sizeBytes),
    duration => (a, b) => a.duration.compareTo(b.duration),
    addTime => (a, b) => a.addTime.compareTo(b.addTime),
    editTime => (a, b) => a.editTime.compareTo(b.editTime),
    _ => (_, _) => 0,
  };

  /// 返回该曲目在当前排序依据下的分组键（Collation.group），歌手只取第一位。
  /// 不分组的排序依据返回 null。
  String? groupSource(TrackInfo m) => switch (this) {
    TracksSort.title => m.titleCollation.group,
    TracksSort.artists => m.primaryArtistCollation.group,
    TracksSort.album => m.albumCollation.group,
    _ => null,
  };
}

/// 返回排好序的新列表（不修改入参）。
List<TrackInfo> sortTracks(
  List<TrackInfo> list,
  SortState<TrackInfo, TracksSort> sortState,
  Map<String, TrackStats>? statBySourceKey,
) {
  final result = [...list];

  int discNumberComparator(TrackInfo a, TrackInfo b) {
    if (a.discNumber == null || b.discNumber == null) return 0;
    return a.discNumber!.compareTo(b.discNumber!);
  }

  int trackNumberComparator(TrackInfo a, TrackInfo b) {
    if (a.trackNumber == null || b.trackNumber == null) return 0;
    return a.trackNumber!.compareTo(b.trackNumber!);
  }

  switch (sortState.method) {
    case TracksSort.title:
      final comparators = [
        TracksSort.title.comparator,
        TracksSort.album.comparator,
        discNumberComparator,
        trackNumberComparator,
        TracksSort.artists.comparator,
        TracksSort.sourceKey.comparator,
      ];
      result.sort(
        (a, b) =>
            compareChain<TrackInfo>(a, b, comparators, sortState.descending),
      );
    case TracksSort.artists:
      final comparators = [
        TracksSort.artists.comparator,
        TracksSort.title.comparator,
        TracksSort.album.comparator,
        discNumberComparator,
        trackNumberComparator,
        TracksSort.sourceKey.comparator,
      ];
      result.sort(
        (a, b) =>
            compareChain<TrackInfo>(a, b, comparators, sortState.descending),
      );
    case TracksSort.album:
      final comparators = [
        TracksSort.album.comparator,
        discNumberComparator,
        trackNumberComparator,
        TracksSort.title.comparator,
        TracksSort.artists.comparator,
        TracksSort.sourceKey.comparator,
      ];
      result.sort(
        (a, b) =>
            compareChain<TrackInfo>(a, b, comparators, sortState.descending),
      );

    case TracksSort.sourceKey:
      final comparators = [TracksSort.sourceKey.comparator];
      result.sort(
        (a, b) =>
            compareChain<TrackInfo>(a, b, comparators, sortState.descending),
      );

    case TracksSort.sizeBytes:
      final comparators = [
        TracksSort.sizeBytes.comparator,
        TracksSort.title.comparator,
        TracksSort.album.comparator,
        discNumberComparator,
        trackNumberComparator,
        TracksSort.artists.comparator,
        TracksSort.sourceKey.comparator,
      ];
      result.sort(
        (a, b) =>
            compareChain<TrackInfo>(a, b, comparators, sortState.descending),
      );
    case TracksSort.duration:
      final comparators = [
        TracksSort.duration.comparator,
        TracksSort.title.comparator,
        TracksSort.album.comparator,
        discNumberComparator,
        trackNumberComparator,
        TracksSort.artists.comparator,
        TracksSort.sourceKey.comparator,
      ];
      result.sort(
        (a, b) =>
            compareChain<TrackInfo>(a, b, comparators, sortState.descending),
      );
    case TracksSort.playCount:
      if (statBySourceKey != null) {
        final comparators = [
          (TrackInfo a, TrackInfo b) {
            final aCount = statBySourceKey[a.sourceKey]?.playCount ?? 0;
            final bCount = statBySourceKey[b.sourceKey]?.playCount ?? 0;
            return aCount.compareTo(bCount);
          },
          TracksSort.title.comparator,
          TracksSort.album.comparator,
          discNumberComparator,
          trackNumberComparator,
          TracksSort.artists.comparator,
          TracksSort.sourceKey.comparator,
        ];
        result.sort(
          (a, b) =>
              compareChain<TrackInfo>(a, b, comparators, sortState.descending),
        );
      }
    case TracksSort.addTime:
      final comparators = [
        TracksSort.addTime.comparator,
        TracksSort.title.comparator,
        TracksSort.album.comparator,
        discNumberComparator,
        trackNumberComparator,
        TracksSort.artists.comparator,
        TracksSort.sourceKey.comparator,
      ];
      result.sort(
        (a, b) =>
            compareChain<TrackInfo>(a, b, comparators, sortState.descending),
      );
    case TracksSort.editTime:
      final comparators = [
        TracksSort.editTime.comparator,
        TracksSort.title.comparator,
        TracksSort.album.comparator,
        discNumberComparator,
        trackNumberComparator,
        TracksSort.artists.comparator,
        TracksSort.sourceKey.comparator,
      ];
      result.sort(
        (a, b) =>
            compareChain<TrackInfo>(a, b, comparators, sortState.descending),
      );
  }

  return result;
}
