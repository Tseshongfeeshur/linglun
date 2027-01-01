import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/processor/search/search_in_keys.dart';
import 'package:linglun/core/processor/search/search_key_of.dart';
import 'package:linglun/core/repositories/tracks_repo/models/artist_info.dart';
import 'package:linglun/core/repositories/tracks_repo/models/track_info.dart';
import 'package:linglun/core/repositories/tracks_repo/sorted_tracks_provider.dart';
import 'package:linglun/core/text/collation.dart';
import 'package:linglun/features/artists/processor/search/artists_keyword_provider.dart';
import 'package:linglun/features/artists/processor/sort/artists_sort_provider.dart';
import 'package:linglun/features/artists/processor/sort/sort_artists.dart';

final artistsProvider = Provider.autoDispose<AsyncValue<List<ArtistInfo>>>((
  ref,
) {
  return ref.watch(libraryTracksProvider).whenData((data) {
    final artistById =
        <
          int,
          // 不能丢失 id 和信息的对应关系
          ({String name, Collation nameCollation, List<TrackInfo> tracks})
        >{};
    for (final track in data) {
      for (var i = 0; i < track.artistIds.length; i++) {
        final id = track.artistIds[i];
        final name = track.artists[i];
        final nameCollation = track.artistCollations[i];
        (artistById[id] ??= (
          name: name,
          nameCollation: nameCollation,
          tracks: [],
        )).tracks.add(track);
      }
    }

    final result = artistById.entries
        .map(
          (i) => ArtistInfo(
            id: i.key,
            name: i.value.name,
            nameCollation: i.value.nameCollation,
            searchKey: searchKeyOf([
              SearchKeyClip(
                text: i.value.name,
                sort: i.value.nameCollation.sort,
              ),
            ]),
            tracks: i.value.tracks,
          ),
        )
        .toList();
    return result;
  });
});

// 数据 + 排序
final sortedArtistsProvider =
    Provider.autoDispose<AsyncValue<List<ArtistInfo>>>((ref) {
      final artists = ref.watch(artistsProvider);
      final sortState = ref.watch(artistsSortProvider);

      return artists.whenData((data) => sortArtists(data, sortState));
    });

// 过滤
final processedArtistsProvider =
    Provider.autoDispose<AsyncValue<List<ArtistInfo>>>((ref) {
      final sorted = ref.watch(sortedArtistsProvider);
      final keyword = ref.watch(artistsKeywordProvider);

      return sorted.whenData(
        (data) => filterByKeyword(data, (i) => i.searchKey, keyword),
      );
    });
