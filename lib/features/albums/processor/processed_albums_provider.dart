import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/processor/search/search_in_keys.dart';
import 'package:linglun/core/processor/search/search_key_of.dart';
import 'package:linglun/core/repositories/tracks_repo/models/album_info.dart';
import 'package:linglun/core/repositories/tracks_repo/models/track_info.dart';
import 'package:linglun/core/repositories/tracks_repo/tracks_provider.dart';
import 'package:linglun/features/albums/processor/search/albums_keyword_provider.dart';
import 'package:linglun/features/albums/processor/sort/albums_sort_provider.dart';
import 'package:linglun/features/albums/processor/sort/sort_albums.dart';

final albumsProvider = Provider.autoDispose<AsyncValue<List<AlbumInfo>>>((ref) {
  return ref.watch(libraryTracksProvider).whenData((data) {
    final byKey = <String, List<TrackInfo>>{};
    for (final track in data) {
      final key = track.albumKey;
      if (key == null) continue;

      // `??=` ：若为空则赋值
      (byKey[key] ??= []).add(track);
    }

    final result = <AlbumInfo>[];
    for (final e in byKey.entries) {
      final key = e.key;
      final tracks = e.value
        ..sort((a, b) {
          final aDisc = a.discNumber;
          final bDisc = b.discNumber;
          // 缺失碟片号排在末尾
          if (aDisc != bDisc) {
            if (aDisc == null) return 1;
            if (bDisc == null) return -1;
            return aDisc.compareTo(bDisc);
          }

          final aTrnum = a.trackNumber;
          final bTrnum = b.trackNumber;
          // 缺失音轨号排在末尾
          if (aTrnum == null) return bTrnum == null ? 0 : 1;
          if (bTrnum == null) return -1;

          return aTrnum.compareTo(bTrnum);
        });

      var duration = Duration.zero;
      for (final t in tracks) {
        duration += t.duration;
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
          duration: duration,
          tracks: tracks,
        ),
      );
    }
    return result;
  });
});

// 数据 + 排序
final sortedAlbumsProvider = Provider.autoDispose<AsyncValue<List<AlbumInfo>>>((
  ref,
) {
  final albums = ref.watch(albumsProvider);
  final sortState = ref.watch(albumsSortProvider);

  return albums.whenData((data) => sortAlbums(data, sortState));
});

// 过滤
final processedAlbumsProvider =
    Provider.autoDispose<AsyncValue<List<AlbumInfo>>>((ref) {
      final sorted = ref.watch(sortedAlbumsProvider);
      final keyword = ref.watch(albumsKeywordProvider);

      return sorted.whenData(
        (data) => filterByKeyword(data, (i) => i.searchKey, keyword),
      );
    });
