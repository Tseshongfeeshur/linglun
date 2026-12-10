import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/processor/search/search_in_keys.dart';
import 'package:linglun/core/processor/search/search_key_of.dart';
import 'package:linglun/core/tracks_repo/tracks_provider.dart';
import 'package:linglun/features/artists/artist_info.dart';
import 'package:linglun/features/artists/processor/search/artists_keyword_provider.dart';
import 'package:linglun/features/artists/processor/sort/artists_sort_provider.dart';
import 'package:linglun/features/artists/processor/sort/sort_artists.dart';

// TODO: [q2] 保持从 tracksProvider 派生是合适的（单一快照、三页一致；且
//   Artists/Albums 表在重新解析曲目后会残留孤儿行，直接读表会冒出“幽灵”条目）
//   。但应改成派生自“已剔除 removed 的曲目”provider，专辑和艺术家共用，过滤只
//   写一处。
final artistsProvider = Provider.autoDispose<AsyncValue<List<ArtistInfo>>>((
  ref,
) {
  return ref.watch(tracksProvider).whenData((data) {
    final artistsById = <int, ArtistInfo>{};
    // FIXME: [bug] 缺少 `track.removed` 过滤（albumsProvider 里有）。后果：曲
    //   目全被移除的艺术家仍显示；曲目数包含已移除曲目；封面可能取到已移除曲
    //   目。
    for (final track in data) {
      for (var i = 0; i < track.artistIds.length; i++) {
        final id = track.artistIds[i];
        final name = track.artists[i];
        final nameCollation = track.artistCollations[i];
        // TODO: [perf] else 分支每次都新建 ArtistInfo 并写回 Map，见
        //   artist_info.dart。改成累积 List 后，这里只需要 `.add(track)`。
        if (artistsById[id] == null) {
          artistsById[id] = ArtistInfo(
            id: id,
            name: name,
            nameCollation: nameCollation,
            searchKey: searchKeyOf([
              SearchKeyClip(text: name, sort: nameCollation.sort),
            ]),
            tracks: [track],
          );
        } else {
          artistsById[id] = artistsById[id]!.addTrack(track);
        }
      }
    }

    final result = artistsById.values.toList();
    return result;
  });
});

// 分开，有利于在处理条件改变时不重新组装艺术家列表
// TODO: [perf] 先搜索再排序：关键词每变一次（防抖后）就整表重排 O(n log n)。
//   过滤不会改变相对顺序，所以应拆成 sortedArtists（依赖数据+排序依据）→
//   processedArtists（依赖 sorted+关键词，只做 O(n) 过滤）。专辑、曲库同理。
final processedArtistsProvider =
    Provider.autoDispose<AsyncValue<List<ArtistInfo>>>((ref) {
      final artists = ref.watch(artistsProvider);

      final keyword = ref.watch(artistsKeywordProvider);
      final sortState = ref.watch(artistsSortProvider);

      return artists.whenData((data) {
        final indexes = searchInKeys(
          // TODO: [perf] 每次都分配一个临时 List<String>，见
          //   search_in_keys.dart。
          data.map((d) => d.searchKey).toList(),
          keyword,
        );
        return sortArtists([for (final i in indexes) data[i]], sortState);
      });
    });
