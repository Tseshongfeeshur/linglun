import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/processor/search/search_in_keys.dart';
import 'package:linglun/core/processor/search/search_key_of.dart';
import 'package:linglun/core/tracks_repo/track_info.dart';
import 'package:linglun/core/tracks_repo/tracks_provider.dart';
import 'package:linglun/core/tracks_repo/album_info.dart';
import 'package:linglun/features/albums/processor/search/albums_keyword_provider.dart';
import 'package:linglun/features/albums/processor/sort/albums_sort_provider.dart';
import 'package:linglun/features/albums/processor/sort/sort_albums.dart';

// TODO: [q1] 这里用 first 是安全的，不需要改成艺术家那种写法：albumKey = 标题
//   \0专辑艺术家，同 key 的曲目这些字段必然相同（都来自同一行 Albums）。艺术
//   家是 曲目↔艺术家 多对多（TrackArtists），没有“代表字段”可取，所以只能按下
//   标逐个聚合。
final albumsProvider = Provider.autoDispose<AsyncValue<List<AlbumInfo>>>((ref) {
  return ref.watch(tracksProvider).whenData((data) {
    final byKey = <String, List<TrackInfo>>{};
    for (final track in data) {
      final key = track.albumKey;
      if (key == null) continue;
      // 过滤掉被移除的文件，其仅在曲库页显示就够了
      // TODO: [dup] removed 过滤抽到共用 provider，见
      //   processed_artists_provider.dart。
      if (track.removed) continue;

      // TODO: [clean] 先 containsKey+addAll（还为单个 key 建了临时 Map），再
      //   `??=`，三步做一件事：只留 `(byKey[key] ??= []).add(track)`。
      if (!byKey.containsKey(key)) {
        byKey.addAll({key: []});
      }
      // `??=` ：若为空则赋值
      (byKey[key] ??= []).add(track);
    }

    final result = <AlbumInfo>[];
    for (final e in byKey.entries) {
      final key = e.key;
      final tracks = e.value;

      var durationMs = 0;
      for (final t in tracks) {
        durationMs += t.durationMs;
      }

      final first = tracks.first;

      final searchKeyClips = [
        SearchKeyClip(text: first.album!, sort: first.albumCollation.sort),
        if (first.albumArtist != null)
          SearchKeyClip(
            text: first.albumArtist!,
            sort: first.albumArtistCollation.sort,
          ),
      ];

      result.add(
        AlbumInfo(
          title: first.album!,
          // albumKey 非空，说明这首曲目有对应的专辑行
          // 专辑行的 title 列非空，所以 album 一定非空
          titleCollation: first.albumCollation,
          artist: first.albumArtist,
          artistCollation: first.albumArtistCollation,
          albumKey: key,
          searchKey: searchKeyOf(searchKeyClips),
          durationMs: durationMs,
          tracks: tracks,
        ),
      );
    }
    return result;
  });
});

// 分开，有利于在处理条件改变时不重新组装专辑列表
final processedAlbumsProvider =
    Provider.autoDispose<AsyncValue<List<AlbumInfo>>>((ref) {
      final albums = ref.watch(albumsProvider);

      final keyword = ref.watch(albumsKeywordProvider);
      final sortState = ref.watch(albumsSortProvider);

      return albums.whenData((data) {
        final indexes = searchInKeys(
          data.map((d) => d.searchKey).toList(),
          keyword,
        );
        return sortAlbums([for (final i in indexes) data[i]], sortState);
      });
    });
