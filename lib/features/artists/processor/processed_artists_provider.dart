import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/text/collation.dart';
import 'package:linglun/core/tracks_repo/track_info.dart';
import 'package:linglun/core/tracks_repo/tracks_provider.dart';
import 'package:linglun/features/artists/artist_info.dart';

final artistsProvider = Provider.autoDispose<AsyncValue<List<ArtistInfo>>>((
  ref,
) {
  return ref.watch(tracksProvider).whenData((data) {
    final tracksById = <int, List<TrackInfo>>{};
    final artistById = <int, String>{};
    final artistCollationById = <int, Collation>{};
    for (final track in data) {
      // for (final id in track.artistIds) {
      //   (tracksById[id] ??= []).add(track);
      //   artistById[id] ?? =
      // }

      for (var i = 0; i < track.artistIds.length; i++) {
        final id = track.artistIds[i];
        (tracksById[id] ??= []).add(track);
        artistById[id] ??= track.artists[i];
        artistCollationById[id] ??= track.artistCollations[i];
      }
    }

    final result = <ArtistInfo>[];
    // for (final e in byId.entries) {
    //   final id = e.key;
    //   final tracks = e.value;
    //   result.add(
    //     ArtistInfo(
    //       id: id,
    //       name: tracks.first.artists.first,
    //       nameCollation: tracks.first.artistCollations.first,
    //       tracks: tracks,
    //     ),
    //   );
    // }
    final byIdEntries = tracksById.entries.toList();
    for (var i = 0; i <= byIdEntries.length; i++) {
      final id = byIdEntries[i].key;
      final tracks = byIdEntries[i].value;

      result.add(
        ArtistInfo(
          id: id,
          name: artistById[id]!,
          nameCollation: artistCollationById[id]!,
          tracks: tracks,
        ),
      );
    }

    return result;
  });
});

// 分开，有利于在处理条件改变时不重新组装艺术家列表
final processedArtistsProvider =
    Provider.autoDispose<AsyncValue<List<ArtistInfo>>>((ref) {
      return ref.watch(artistsProvider);
    });
