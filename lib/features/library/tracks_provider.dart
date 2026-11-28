import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/features/library/track_info.dart';
import 'package:linglun/features/library/tracks_repo.dart';
import 'package:linglun/features/library/track_sort.dart';
import 'package:linglun/core/database/database_provider.dart';

// 与仓库通信
final tracksRepoProvider = Provider<TracksRepo>((ref) {
  final db = ref.watch(databaseProvider);
  return TracksRepo(db);
});

/// 全局曲库（含被标记 removed 的曲目）监听
final tracksProvider = StreamProvider<List<TrackInfo>>(
  (ref) => ref.watch(tracksRepoProvider).watchTracks(),
);

final groupedTracksProvider = Provider.autoDispose
    .family<AsyncValue<List<TrackListItemType>>, SortConfig>((ref, sortConfig) {
      return ref
          .watch(tracksProvider)
          .whenData(
            (data) =>
                groupTrackList(sortTrackList(data, sortConfig), sortConfig),
          );
    });
