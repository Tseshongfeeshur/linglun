import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/tracks_repo/track_info.dart';
import 'package:linglun/core/tracks_repo/tracks_provider.dart';
import 'package:linglun/features/albums/album_info.dart';
import 'package:linglun/features/albums/processer/sort/albums_sort_provider.dart';
import 'package:linglun/features/albums/processer/sort/albums_sort_state.dart';

// import 'package:linglun/features/albums/processer/search/albums_keyword_provider.dart';
// import 'package:linglun/features/albums/processer/sort/albums_sort_provider.dart';

final processedAlbumsProvider =
    Provider.autoDispose<AsyncValue<List<AlbumInfo>>>((ref) {
      final sortState = ref.watch(albumsSortProvider);
      // final keyword = ref.watch(albumsKeywordProvider);
      return ref.watch(tracksProvider).whenData((data) {
        final entries = data
            .where((i) => i.album != null)
            .map(
              (i) => MapEntry<AlbumInfo, TrackInfo>(
                AlbumInfo(
                  title: i.album!,
                  titleCollation: i.albumCollation,
                  artist: i.albumArtist,
                  artistCollation: i.albumArtistCollation,
                  key: i.albumKey!,
                  tracks: [],
                ),
                i,
              ),
            );

        final albumsMap = <AlbumInfo, List<TrackInfo>>{};
        for (final e in entries) {
          final album = e.key;
          final track = e.value;
          if (!albumsMap.containsKey(album)) {
            albumsMap.addAll({album: []});
          }
          albumsMap[album]!.add(track);
        }

        var result = <AlbumInfo>[];
        for (final e in albumsMap.entries) {
          final album = e.key;
          final tracks = e.value;

          result.add(
            AlbumInfo(
              title: album.title,
              titleCollation: album.titleCollation,
              artistCollation: album.artistCollation,
              key: album.key,
              tracks: tracks,
            ),
          );
        }
        return sortAlbums(result, sortState);
      });
    });
