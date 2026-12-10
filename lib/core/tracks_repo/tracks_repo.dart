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

  // TODO: [naming] 局部变量叫 albumArtist / albumArtistId / newArtist，但这个
  //   函数服务所有艺术家（曲目艺术家+专辑艺术家）→ artist / artistId。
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

  // TODO: [perf] 每首歌每个艺术家一次 select（+insert）、每个专辑、每首曲目、
  //   每次关联各一次 select：一次全量扫描是 10+ 次查询/首，而同一个艺术家会被
  //   重复查几千次。在这个方法里放局部缓存 Map<String,int> artistIdByName、
  //   Map<String,int> albumIdByKey，能省掉大头。
  Future<void> update({
    required List<NewTrackInfo> parsed,
    // Map<String sourceKey, String uri>
    required Map<String, String> skipped,
    required List<String> missed,
  }) async {
    await _db.transaction(() async {
      for (final track in parsed) {
        // TODO: [doc] 这里并没有创建事务（事务在最外层 _db.transaction），注
        //   释过时。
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
          // FIXME: [data] 已有曲目重新解析后，专辑/艺术家可能变了（改过标签）
          //   ，旧的 Albums/Artists 行就成了孤儿，只有 delete() 才清理孤儿。
          //   后果：库里残留没有曲目的专辑/艺术家。现在 UI 从 tracks 派生所以
          //   看不出来，但直接读这两张表就会冒出“幽灵”条目。把孤儿清理抽成
          //   _pruneOrphans(candidateAlbumIds, candidateArtistIds)，update 和
          //   delete 共用。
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
            // TODO: [perf] 逐行删除 →
            //   `(_db.delete(_db.trackArtists)..where((t) =>
            //   t.trackId.equals(trackId))).go()`；下面的插入也可用 batch。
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

      // TODO: [perf] 先 select 再 update 是多余的（where 不命中就是 0 行）；
      //   missed 同理，还可以 sourceKey.isIn(...) 一条语句（注意变量上限，分
      //   块）。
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
      // TODO: [perf] 为了求“还被引用的 albumId”把 tracks 整行全读出来。用
      //   selectOnly+distinct，或一条 DELETE ... WHERE id IN (...) AND NOT
      //   EXISTS (SELECT 1 FROM tracks WHERE album_id = albums.id)；艺术家同
      //   理。另外 sourceKeys.isIn 在大量选中时有 SQLite 变量个数上限，要分块
      //   。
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

  // FIXME: [race] 四次独立查询没放进同一个事务：两次查询之间若有写入（扫描提
  //   交/删除），会读到不一致的快照，极端情况下 artistMap[e]! 抛空异常，
  //   tracksProvider 整个进入 error。用 _db.transaction(() async {...}) 包起
  //   来。
  Future<List<TrackInfo>> _loadTracks() async {
    final trackRows = await _db.select(_db.tracks).get();

    final artistRows = await _db.select(_db.artists).get();
    // TODO: [perf] 全量读 4 张表 + 每首曲目建对象 + searchKeyOf，全在 UI
    //   isolate 上，任何一张表变动（将来包括 playCount+1）都整个重来。先量一
    //   下耗时（Stopwatch），再决定拆“静态库数据/易变用户数据”或放 isolate。
    //   另：artistMap[x]! 每个艺术家查了 3–4 次（name/collation/searchKey），
    //   album.albumArtistId 也查了 4 次，先取出局部变量；Map 可用 {for (final
    //   e in rows) e.id: e}。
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
      var artistIds = trackArtistMap[row.id] ?? [];

      final artists = artistIds.map((e) => artistMap[e]!.name).toList();
      final artistCollations = artistIds.isEmpty
          ? [collationOfNullable(null)]
          : artistIds
                .map(
                  (i) => Collation(
                    group: artistMap[i]!.nameGroup,
                    sort: artistMap[i]!.nameSort,
                  ),
                )
                .toList();
      final album = albumMap[row.albumId];

      final searchKeyClips = [
        SearchKeyClip(text: row.title, sort: row.titleSort),
      ];
      searchKeyClips.addAll(
        artistIds
            .map(
              (e) => SearchKeyClip(
                text: artistMap[e]!.name,
                sort: artistMap[e]!.nameSort,
              ),
            )
            .toList(),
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
        artistIds: artistIds,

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

  // TODO: [design] `SELECT 1` + readsFrom 是借 customSelect 订阅表变化的 hack
  //   ，每次还白跑一条 SQL；可查 drift 文档里的
  //   tableUpdates(TableUpdateQuery.onAllTables(...)) 明确表达。asyncMap 会把
  //   重载排队：变化连发时每次都全量重载，改成 debounce / 只保留最新一次（
  //   rxdart switchMap）。
  Stream<List<TrackInfo>> watchTracks() => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {_db.tracks, _db.artists, _db.albums, _db.trackArtists},
      )
      .watch()
      .asyncMap((_) => _loadTracks());
}
