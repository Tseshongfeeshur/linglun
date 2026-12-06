import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:linglun/core/database/database.dart';
import 'package:linglun/core/processor/search/search_key_of.dart';
import 'package:linglun/core/text/collation.dart';
import 'package:linglun/core/tracks_repo/new_track_info.dart';
import 'package:linglun/core/tracks_repo/track_info.dart';
import 'package:linglun/core/text/collation_of.dart';

class TracksRepo {
  final LinglunDatabase _db;
  new(this._db);

  Future<int> _findOrCreateArtist(String name) async {
    int albumArtistId;

    final albumArtist = await (_db.select(
      _db.artists,
    )..where((tbl) => tbl.name.equals(name))).getSingleOrNull();
    // 若还没有该艺术家
    if (albumArtist == null) {
      final collation = collationOf(name);

      final newArtist = await _db
          .into(_db.artists)
          .insert(
            ArtistsCompanion.insert(
              name: name,
              nameGroup: collation.group,
              nameSort: collation.sort,
            ),
          );
      albumArtistId = newArtist;
    } else {
      albumArtistId = albumArtist.id;
    }

    return albumArtistId;
  }

  Future<void> update({
    required List<NewTrackInfo> parsed,
    // Map<String sourceKey, String uri>
    required Map<String, String> skipped,
    required List<String> missed,
  }) async {
    await _db.transaction(() async {
      for (final track in parsed) {
        // 创建一个事务
        var artistIds = <int>[];
        int? albumArtistId;
        int? albumId;
        int trackId;

        // 先查艺术家是否全部入库
        for (var i = 0; i < track.artists.length; i++) {
          artistIds.add(await _findOrCreateArtist(track.artists[i]));
        }
        // 专辑艺术家
        if (track.albumArtist != null) {
          albumArtistId = await _findOrCreateArtist(track.albumArtist!);
        }

        // 再查专辑是否入库
        if (track.album != null) {
          final albumKey = '${track.album}\u0000${track.albumArtist ?? ''}';
          final oldAlbum = await (_db.select(
            _db.albums,
          )..where((tbl) => tbl.albumKey.equals(albumKey))).getSingleOrNull();
          // 若还没有该专辑
          if (oldAlbum == null) {
            final album = track.album!;
            final albumCollation = collationOf(album);

            final newAlbum = await _db
                .into(_db.albums)
                .insert(
                  AlbumsCompanion.insert(
                    albumArtistId: Value(albumArtistId),
                    albumKey: albumKey,
                    title: album,
                    titleGroup: albumCollation.group,
                    titleSort: albumCollation.sort,
                  ),
                );
            albumId = newAlbum;
          } else {
            // 如果专辑艺术家变了根本就走不到这儿，所以按没变处理
            albumId = oldAlbum.id;
          }
        }

        // 才能插入曲目
        final oldTrack =
            await (_db.select(_db.tracks)
                  ..where((tbl) => tbl.sourceKey.equals(track.sourceKey)))
                .getSingleOrNull();

        final title = track.title;
        final titleCollation = collationOf(title);

        // 如果库中还没有
        if (oldTrack == null) {
          final newTrack = await _db
              .into(_db.tracks)
              .insert(
                TracksCompanion.insert(
                  uri: track.uri,
                  sourceKey: track.sourceKey,
                  fileName: track.fileName,
                  title: title,
                  titleGroup: titleCollation.group,
                  titleSort: titleCollation.sort,
                  albumId: Value(albumId),
                  sizeBytes: track.sizeBytes,
                  durationMs: track.durationMs,
                  editTime: track.editTime,
                  trackGainUpdated: false,
                  playCount: 0,
                  addTime: DateTime.now(),
                  removed: false,
                ),
              );
          trackId = newTrack;
        } else {
          // 若库中已有则更新
          await (_db.update(
            _db.tracks,
          )..where((tbl) => tbl.id.equals(oldTrack.id))).write(
            TracksCompanion(
              uri: Value(track.uri),
              sourceKey: Value(track.sourceKey),
              fileName: Value(track.fileName),
              title: Value(title),
              titleGroup: Value(titleCollation.group),
              titleSort: Value(titleCollation.sort),
              albumId: Value(albumId),
              sizeBytes: Value(track.sizeBytes),
              durationMs: Value(track.durationMs),
              editTime: Value(track.editTime),
              trackGainUpdated: const Value(false),
              removed: const Value(false),
            ),
          );
          trackId = oldTrack.id;
        }

        // 最后关联艺术家
        final oldArtistRows =
            await ((_db.select(_db.trackArtists)
                    ..where((tbl) => tbl.trackId.equals(trackId)))
                  ..orderBy([(tbl) => OrderingTerm.asc(tbl.position)]))
                .get();
        final oldArtistIds = oldArtistRows.map((e) => e.artistId).toList();
        // 如果有变化
        if (!listEquals(oldArtistIds, artistIds)) {
          // 删掉
          for (final row in oldArtistRows) {
            await _db.delete(_db.trackArtists).delete(row);
          }
          // 重建
          for (var i = 0; i < artistIds.length; i++) {
            await _db
                .into(_db.trackArtists)
                .insert(
                  TrackArtistsCompanion.insert(
                    trackId: trackId,
                    artistId: artistIds[i],
                    position: i,
                  ),
                );
          }
        }
      }

      for (final pair in skipped.entries) {
        final sourceKey = pair.key;
        final uri = pair.value;

        final old = await (_db.select(
          _db.tracks,
        )..where((tbl) => tbl.sourceKey.equals(sourceKey))).getSingleOrNull();
        // 如果曲库中有
        if (old != null) {
          await (_db.update(
            _db.tracks,
          )..where((tbl) => tbl.id.equals(old.id))).write(
            TracksCompanion(uri: Value(uri), removed: const Value(false)),
          );
        }
      }

      for (final sourceKey in missed) {
        final old = await (_db.select(
          _db.tracks,
        )..where((tbl) => tbl.sourceKey.equals(sourceKey))).getSingleOrNull();
        // 如果曲库中有
        if (old != null) {
          await (_db.update(_db.tracks)..where((tbl) => tbl.id.equals(old.id)))
              .write(const TracksCompanion(removed: Value(true)));
        }
      }
    });
  }

  Future<void> delete(List<String> sourceKeys) async {
    if (sourceKeys.isEmpty) return;
    await _db.transaction(() async {
      final trackRows = await (_db.select(
        _db.tracks,
      )..where((tbl) => tbl.sourceKey.isIn(sourceKeys))).get();
      // 目标曲目
      final trackIds = trackRows.map((i) => i.id).toList();
      // 目标专辑
      final albumIds = {for (final i in trackRows) ?i.albumId};

      final artistRows = await (_db.select(
        _db.trackArtists,
      )..where((tbl) => tbl.trackId.isIn(trackIds))).get();
      final albumRows = await (_db.select(
        _db.albums,
      )..where((tbl) => tbl.id.isIn(albumIds))).get();
      // 目标艺术家
      final artistIds = {
        ...artistRows.map((i) => i.artistId),
        for (final i in albumRows) ?i.albumArtistId,
      };

      // 删除曲目
      await (_db.delete(
        _db.tracks,
      )..where((tbl) => tbl.sourceKey.isIn(sourceKeys))).go();

      // 清孤儿专辑：候选 albumId 里，不再被任何曲目引用的，批量删。
      final stillUsedAlbumIds =
          (await (_db.select(
                _db.tracks,
              )..where((tbl) => tbl.albumId.isIn(albumIds))).get())
              .map((i) => i.albumId)
              .toSet();
      final albumIdsToDel = albumIds.difference({
        for (final id in stillUsedAlbumIds) ?id,
      });
      await (_db.delete(
        _db.albums,
      )..where((tbl) => tbl.id.isIn(albumIdsToDel))).go();

      // 清孤儿艺术家：候选 artistId 里，既不在 TrackArtists 里，也不是任何专辑
      // 的 albumArtistId 的，批量删。
      final stillUsedArtistIds =
          (await (_db.select(
                _db.trackArtists,
              )..where((tbl) => tbl.artistId.isIn(artistIds))).get())
              .map((i) => i.artistId)
              .toSet();
      final stillUsedAlbumArtistIds =
          (await (_db.select(
                _db.albums,
              )..where((tbl) => tbl.albumArtistId.isIn(artistIds))).get())
              .map((i) => i.albumArtistId)
              .toSet();
      final artistIdsToDel = artistIds.difference({
        ...stillUsedArtistIds,
        for (final id in stillUsedAlbumArtistIds) ?id,
      });
      await (_db.delete(
        _db.artists,
      )..where((tbl) => tbl.id.isIn(artistIdsToDel))).go();
    });
  }

  Future<List<TrackInfo>> _loadTracks() async {
    final trackRows = await _db.select(_db.tracks).get();

    final artistRows = await _db.select(_db.artists).get();
    final artistMap = Map.fromEntries(artistRows.map((e) => MapEntry(e.id, e)));

    final albumRows = await _db.select(_db.albums).get();
    final albumMap = Map.fromEntries(albumRows.map((e) => MapEntry(e.id, e)));

    final trackArtistRows = await (_db.select(
      _db.trackArtists,
    )..orderBy([(tbl) => OrderingTerm.asc(tbl.position)])).get();
    var trackArtistMap = <int, List<int>>{};
    for (final i in trackArtistRows) {
      trackArtistMap.putIfAbsent(i.trackId, () => []).add(i.artistId);
    }

    final result = trackRows.map((row) {
      var artistIds = trackArtistMap[row.id];
      if (artistIds?.isEmpty ?? false) artistIds = null;

      final artists = artistIds?.map((e) => artistMap[e]!.name).toList() ?? [];
      final artistCollations =
          artistIds
              ?.map(
                (i) => Collation(
                  group: artistMap[i]!.nameGroup,
                  sort: artistMap[i]!.nameSort,
                ),
              )
              .toList() ??
          [collationOfNullable(null)];
      final album = albumMap[row.albumId];

      final searchKeyClips = [
        SearchKeyClip(text: row.title, sort: row.titleSort),
      ];
      searchKeyClips.addAll(
        artistIds
                ?.map(
                  (e) => SearchKeyClip(
                    text: artistMap[e]!.name,
                    sort: artistMap[e]!.nameSort,
                  ),
                )
                .toList() ??
            [],
      );
      if (album != null) {
        searchKeyClips.add(
          SearchKeyClip(text: album.title, sort: album.titleSort),
        );
      }

      return TrackInfo(
        sourceKey: row.sourceKey,

        title: row.title,
        titleCollation: Collation(group: row.titleGroup, sort: row.titleSort),

        artists: artists,
        artistCollations: artistCollations,

        album: album?.title,
        albumCollation: album == null
            ? collationOfNullable(null)
            : Collation(group: album.titleGroup, sort: album.titleSort),
        albumArtist: album == null
            ? null
            : artistMap[album.albumArtistId]?.name,
        albumArtistCollation:
            (album == null || artistMap[album.albumArtistId] == null)
            ? collationOfNullable(null)
            : Collation(
                group: artistMap[album.albumArtistId]!.nameGroup,
                sort: artistMap[album.albumArtistId]!.nameSort,
              ),
        albumKey: album?.albumKey,

        uri: row.uri,
        fileName: row.fileName,
        searchKey: searchKeyOf(searchKeyClips),

        sizeBytes: row.sizeBytes,
        durationMs: row.durationMs,
        editTime: row.editTime,
        trackGainUpdated: row.trackGainUpdated,

        playCount: row.playCount,
        addTime: row.addTime,
        removed: row.removed,
      );
    }).toList();

    return result;
  }

  Stream<List<TrackInfo>> watchTracks() => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {_db.tracks, _db.artists, _db.albums, _db.trackArtists},
      )
      .watch()
      .asyncMap((_) => _loadTracks());
}
