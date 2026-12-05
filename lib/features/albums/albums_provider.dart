import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/tracks_repo/track_info.dart';
import 'package:linglun/core/tracks_repo/tracks_provider.dart';
import 'package:linglun/features/albums/album_info.dart';
import 'package:linglun/features/albums/processor/sort/albums_sort_provider.dart';
import 'package:linglun/features/albums/processor/sort/sort_albums.dart';

// import 'package:linglun/features/albums/processer/search/albums_keyword_provider.dart';
// import 'package:linglun/features/albums/processer/sort/albums_sort_provider.dart';

final processedAlbumsProvider =
    Provider.autoDispose<AsyncValue<List<AlbumInfo>>>((ref) {
      final sortState = ref.watch(albumsSortProvider);
      // final keyword = ref.watch(albumsKeywordProvider);
      return ref.watch(tracksProvider).whenData((data) {
        final byKey = <String, List<TrackInfo>>{};
        for (final d in data) {
          final key = d.albumKey;
          if (key == null) continue;

          if (!byKey.containsKey(key)) {
            byKey.addAll({key: []});
          }
          byKey[key]!.add(d);
        }

        var result = <AlbumInfo>[];
        for (final e in byKey.entries) {
          final key = e.key;
          final tracks = e.value;

          result.add(
            AlbumInfo(
              title: tracks.first.album!,
              // albumKey 非空，说明这首曲目有对应的专辑行
              // 专辑行的 title 列非空，所以 album 一定非空
              titleCollation: tracks.first.albumCollation,
              artist: tracks.first.albumArtist,
              artistCollation: tracks.first.albumArtistCollation,
              albumKey: key,
              tracks: tracks,
            ),
          );
        }
        return sortAlbums(result, sortState);
      });
    });
