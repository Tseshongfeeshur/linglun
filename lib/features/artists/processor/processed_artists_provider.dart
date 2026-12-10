import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/processor/search/search_in_keys.dart';
import 'package:linglun/core/processor/search/search_key_of.dart';
import 'package:linglun/core/tracks_repo/tracks_provider.dart';
import 'package:linglun/features/artists/artist_info.dart';
import 'package:linglun/features/artists/processor/search/artists_keyword_provider.dart';
import 'package:linglun/features/artists/processor/sort/artists_sort_provider.dart';
import 'package:linglun/features/artists/processor/sort/sort_artists.dart';

final artistsProvider = Provider.autoDispose<AsyncValue<List<ArtistInfo>>>((
  ref,
) {
  return ref.watch(tracksProvider).whenData((data) {
    final artistsById = <int, ArtistInfo>{};
    for (final track in data) {
      for (var i = 0; i < track.artistIds.length; i++) {
        final id = track.artistIds[i];
        final name = track.artists[i];
        final nameCollation = track.artistCollations[i];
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
final processedArtistsProvider =
    Provider.autoDispose<AsyncValue<List<ArtistInfo>>>((ref) {
      final artists = ref.watch(artistsProvider);

      final keyword = ref.watch(artistsKeywordProvider);
      final sortState = ref.watch(artistsSortProvider);

      return artists.whenData((data) {
        final indexes = searchInKeys(
          data.map((d) => d.searchKey).toList(),
          keyword,
        );
        return sortArtists([for (final i in indexes) data[i]], sortState);
      });
    });
