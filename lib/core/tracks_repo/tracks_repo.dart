import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:linglun/core/database/database.dart';
import 'package:linglun/core/processor/search/search_key_of.dart';
import 'package:linglun/core/text/collation.dart';
import 'package:linglun/core/tracks_repo/models/new_track_info.dart';
import 'package:linglun/core/tracks_repo/models/track_info.dart';
import 'package:linglun/core/text/collation_of.dart';

/// 曲目数据的统一访问入口。
///
/// 负责维护曲目、艺术家、专辑及其关联表之间的一致性。上层不直接操作这些表。
class TracksRepo {
  final LinglunDatabase _db;
  new(this._db);

  /// 按姓名查找艺术家，不存在时创建并返回数据库 ID。
  /// 同名艺术家在当前模型中共用一条记录。
  Future<int> _findOrCreateArtist(String name) async {
    int artistId;

    final artist = await (_db.select(
      _db.artistsTable,
    )..where((tbl) => tbl.name.equals(name))).getSingleOrNull();
    // 若还没有该艺术家
    if (artist == null) {
      final collation = collationOf(name);

      final newArtist = await _db
          .into(_db.artistsTable)
          .insert(
            ArtistsTableCompanion.insert(
              name: name,
              nameGroup: collation.group,
              nameSort: collation.sort,
            ),
          );
      artistId = newArtist;
    } else {
      artistId = artist.id;
    }

    return artistId;
  }

  /// 清理候选集中的孤儿专辑和艺术家。
  ///
  /// 这里只检查本次关系变化影响到的候选 ID，不扫描并清理整个数据库。
  Future<void> _pruneOrphans(
    Set<int> candidateAlbumIds,
    Set<int> candidateArtistIds,
  ) async {
    // 复制集合，避免在清理过程中改变调用方持有的候选集合。
    final albumIdsToCheck = <int>{...candidateAlbumIds};
    final artistIdsToCheck = <int>{...candidateArtistIds};

    // 清孤儿专辑：候选 albumId 里，不再被任何曲目引用的，批量删。
    if (albumIdsToCheck.isNotEmpty) {
      // 先读取候选专辑的专辑艺术家。即使专辑随后被删除，
      // 这些艺术家也可能因此失去最后一个引用。
      final candidateAlbums = await (_db.select(
        _db.albumsTable,
      )..where((tbl) => tbl.id.isIn(candidateAlbumIds))).get();

      artistIdsToCheck.addAll(
        candidateAlbums.map((i) => i.albumArtistId).whereType<int>(),
      );

      final stillUsedAlbumIds = <int>{};
      // SQLite 绑定变量有上限（常见编译配置下为 999 或 32766），
      // 留出余量按 500 一批分块，避免参数过多直接报错。
      final chunkSize = 500;

      final albumIdsToCheckList = albumIdsToCheck.toList();
      for (var i = 0; i < albumIdsToCheckList.length; i += chunkSize) {
        final chunk = albumIdsToCheckList.sublist(
          i,
          (i + chunkSize).clamp(0, albumIdsToCheckList.length),
        );
        // 使用 selectOnly 而不是 select：
        // - select(_db.tracksTable) 会把 tracks 整行所有列都查出来并映射成完整 Track 数据类，
        //   还会受默认查询配置/冗余字段反序列化开销影响；
        // - selectOnly(_db.tracksTable) 只搭一个“基于 tracks 的查询框架”，默认不选任何列，
        //   必须显式调用 addColumns([...]) 指定要返回哪些列，返回类型是 TypedResult（投影行）。
        //
        // distinct: true 等价于 SQL 的 SELECT DISTINCT：
        // 让数据库在结果集层面先去重，减少从 SQLite 传到 Dart 的行数和序列化成本
        // （即便外层最终放进 Set<int>，在数据库层去重也能省 I/O）。
        final query = _db.selectOnly(_db.tracksTable, distinct: true)
          ..addColumns([_db.tracksTable.albumId])
          ..where(_db.tracksTable.albumId.isIn(chunk));
        // 执行查询，拿到 List<TypedResult>（每一项是一条投影后的行记录）。
        final rows = await query.get();
        for (final row in rows) {
          // row.read(col) 是 Drift 在 TypedResult 上提供的按列读取方法：
          // 它根据传入的 GeneratedColumn（这里是 _db.tracksTable.albumId）从当前行里取出对应值，
          // 并按列定义做类型转换；因为 SQL 里可能出现 NULL 或外连接空列，返回类型通常是可空（T?）。
          final id = row.read(_db.tracksTable.albumId);
          if (id != null) stillUsedAlbumIds.add(id);
        }
      }

      // 仍被曲目引用的专辑不能删除，剩下的才是真正的孤儿。
      final albumIdsToDel = albumIdsToCheck.difference(stillUsedAlbumIds);
      await (_db.delete(
        _db.albumsTable,
      )..where((tbl) => tbl.id.isIn(albumIdsToDel))).go();
    }

    // 清孤儿艺术家：候选 artistId 里，既不在 TrackArtists 里，也不是任何专辑
    // 的 albumArtistId 的，批量删。
    if (artistIdsToCheck.isNotEmpty) {
      final stillUsedArtistIds =
          (await (_db.select(
                _db.trackArtistsTable,
              )..where((tbl) => tbl.artistId.isIn(artistIdsToCheck))).get())
              .map((i) => i.artistId)
              .toSet();
      final stillUsedAlbumArtistIds =
          (await (_db.select(_db.albumsTable)
                    ..where((tbl) => tbl.albumArtistId.isIn(artistIdsToCheck)))
                  .get())
              .map((i) => i.albumArtistId)
              .toSet();
      // 艺术家同时可能被曲目艺术家关系和专辑艺术家字段引用。
      // 两种引用都不存在时，才可以删除。
      final artistIdsToDel = artistIdsToCheck.difference({
        ...stillUsedArtistIds,
        for (final id in stillUsedAlbumArtistIds) ?id,
      });
      await (_db.delete(
        _db.artistsTable,
      )..where((tbl) => tbl.id.isIn(artistIdsToDel))).go();
    }
  }

  // TODO: [perf] 每首歌每个艺术家一次 select（+insert）、每个专辑、每首曲目、
  //   每次关联各一次 select：一次全量扫描是 10+ 次查询/首，而同一个艺术家会被
  //   重复查几千次。在这个方法里放局部缓存 Map<String,int> artistIdByName、
  //   Map<String,int> albumIdByKey，能省掉大头。
  /// 将一次扫描产生的三类结果写回曲库。
  ///
  /// [parsed] 是新解析或重新解析成功的曲目。
  /// [skippedUrisBySourceKey] 是文件未变化、只需更新 URI 的曲目。
  /// [missedSourceKeys] 是本次扫描没有发现、需要标记为 removed 的曲目。
  Future<void> update({
    required List<NewTrackInfo> parsed,
    // sourceKey → 新的 URI
    required Map<String, String> skippedUrisBySourceKey,
    // 本次扫描没有发现的曲目
    required List<String> missedSourceKeys,
  }) async {
    // 所有曲目及关联表的修改必须一起成功或一起回滚。
    await _db.transaction(() async {
      final candidateAlbumIds = <int>{};
      // 记录本次关系变化可能影响到的旧专辑和旧艺术家。
      // 真正的孤儿判断统一放在事务末尾。
      final candidateArtistIds = <int>{};

      // ====== 处理本次重新解析成功的曲目 ======
      for (final parsedTrack in parsed) {
        // 当前 track 是扫描器产出的新数据，不一定对应数据库中的新曲目。
        var artistIds = <int>[];
        int? albumArtistId;
        int? albumId;
        int trackId;

        // 确保曲目的每位艺术家都已入库，并收集其 ID。
        for (var i = 0; i < parsedTrack.artists.length; i++) {
          artistIds.add(await _findOrCreateArtist(parsedTrack.artists[i]));
        }

        // 专辑艺术家与曲目艺术家是两套独立关系。
        if (parsedTrack.albumArtist != null) {
          albumArtistId = await _findOrCreateArtist(parsedTrack.albumArtist!);
        }

        // 根据“专辑名 + 专辑艺术家”查找或创建专辑。
        // albumKey 相同表示它们属于同一个专辑实体。
        if (parsedTrack.album != null) {
          final albumKey =
              '${parsedTrack.album}\u0000${parsedTrack.albumArtist ?? ''}';

          final existingAlbum = await (_db.select(
            _db.albumsTable,
          )..where((tbl) => tbl.albumKey.equals(albumKey))).getSingleOrNull();

          if (existingAlbum == null) {
            final album = parsedTrack.album!;
            final albumCollation = collationOf(album);

            albumId = await _db
                .into(_db.albumsTable)
                .insert(
                  AlbumsTableCompanion.insert(
                    albumArtistId: Value(albumArtistId),
                    albumKey: albumKey,
                    title: album,
                    titleGroup: albumCollation.group,
                    titleSort: albumCollation.sort,
                  ),
                );
          } else {
            albumId = existingAlbum.id;
          }
        }

        // 查找同一个 sourceKey 对应的旧曲目。
        final existingTrack =
            await (_db.select(_db.tracksTable)
                  ..where((tbl) => tbl.sourceKey.equals(parsedTrack.sourceKey)))
                .getSingleOrNull();

        final title = parsedTrack.title;
        final titleCollation = collationOf(title);

        if (existingTrack == null) {
          // 没有旧记录，说明这是第一次加入曲库。
          // 第一次发现这首曲目，创建新的曲目记录。
          trackId = await _db
              .into(_db.tracksTable)
              .insert(
                TracksTableCompanion.insert(
                  uri: parsedTrack.uri,
                  sourceKey: parsedTrack.sourceKey,
                  fileName: parsedTrack.fileName,
                  title: title,
                  titleGroup: titleCollation.group,
                  titleSort: titleCollation.sort,
                  albumId: Value(albumId),
                  discNumber: Value(parsedTrack.discNumber),
                  trackNumber: Value(parsedTrack.trackNumber),
                  sizeBytes: parsedTrack.sizeBytes,
                  durationMs: parsedTrack.duration.inMilliseconds,
                  editTime: parsedTrack.editTime,
                ),
              );
          // 初始化曲目的数据
          await _db
              .into(_db.tracksUserdataTable)
              .insert(
                TracksUserdataTableCompanion.insert(
                  trackId: trackId,

                  trackGainUpdated: false,
                  playCount: 0,
                  addTime: DateTime.now(),
                  removed: false,
                ),
              );
        } else {
          // 重新解析后更新曲目元数据
          await (_db.update(
            _db.tracksTable,
          )..where((tbl) => tbl.id.equals(existingTrack.id))).write(
            TracksTableCompanion(
              uri: Value(parsedTrack.uri),
              sourceKey: Value(parsedTrack.sourceKey),
              fileName: Value(parsedTrack.fileName),
              title: Value(title),
              titleGroup: Value(titleCollation.group),
              titleSort: Value(titleCollation.sort),
              albumId: Value(albumId),
              discNumber: Value(parsedTrack.discNumber),
              trackNumber: Value(parsedTrack.trackNumber),
              sizeBytes: Value(parsedTrack.sizeBytes),
              durationMs: Value(parsedTrack.duration.inMilliseconds),
              editTime: Value(parsedTrack.editTime),
            ),
          );
          // 处理曲目数据
          await (_db.update(
            _db.tracksUserdataTable,
          )..where((tbl) => tbl.trackId.equals(existingTrack.id))).write(
            const TracksUserdataTableCompanion(
              // 丢弃增益计算状态和移除状态
              trackGainUpdated: Value(false),
              removed: Value(false),
            ),
            // 保留播放次数和首次入库时间不变
          );

          trackId = existingTrack.id;

          // 记录变化者以备清理
          if (existingTrack.albumId != null) {
            candidateAlbumIds.add(existingTrack.albumId!);
          }
        }

        // 读取这首曲目原有的艺术家关联，稍后与新解析结果比较。
        final existingArtistRows =
            await ((_db.select(_db.trackArtistsTable)
                    ..where((tbl) => tbl.trackId.equals(trackId)))
                  ..orderBy([(tbl) => OrderingTerm.asc(tbl.position)]))
                .get();

        final existingArtistIds = existingArtistRows
            .map((e) => e.artistId)
            .toList();

        // 记录变化者以备清理
        candidateArtistIds.addAll(existingArtistIds);

        // 只有艺术家顺序或内容发生变化时，才重建关联表。
        // 顺序也属于数据，因为它决定首位艺术家和界面显示顺序。
        if (!listEquals(existingArtistIds, artistIds)) {
          // 删除旧的曲目-艺术家关系。
          for (final row in existingArtistRows) {
            await _db.delete(_db.trackArtistsTable).delete(row);
          }

          // 按当前顺序插入新的曲目-艺术家关系。
          for (var i = 0; i < artistIds.length; i++) {
            await _db
                .into(_db.trackArtistsTable)
                .insert(
                  TrackArtistsTableCompanion.insert(
                    trackId: trackId,
                    artistId: artistIds[i],
                    position: i,
                  ),
                );
          }
        }
      }

      // ====== 文件未变化，只需更新 URI，并取消 removed 标记 ======
      // skipped 曲目不重新解析标签，也不会改变专辑或艺术家关系。
      for (final pair in skippedUrisBySourceKey.entries) {
        final sourceKey = pair.key;
        final uri = pair.value;

        final old = await (_db.select(
          _db.tracksTable,
        )..where((tbl) => tbl.sourceKey.equals(sourceKey))).getSingleOrNull();

        if (old != null) {
          // 更新曲目 uri
          await (_db.update(_db.tracksTable)
                ..where((tbl) => tbl.id.equals(old.id)))
              .write(TracksTableCompanion(uri: Value(uri)));

          // 更新用户数据
          await (_db.update(
            _db.tracksUserdataTable,
          )..where((tbl) => tbl.trackId.equals(old.id))).write(
            // 重置移除状态，因为的确扫描到了
            const TracksUserdataTableCompanion(removed: Value(false)),
          );
        }
      }

      // ====== 本次扫描没有发现的曲目保留记录，标记为 removed ======
      // 保留记录可以继续保存播放次数等历史数据。
      for (final sourceKey in missedSourceKeys) {
        final old = await (_db.select(
          _db.tracksTable,
        )..where((tbl) => tbl.sourceKey.equals(sourceKey))).getSingleOrNull();

        if (old != null) {
          await (_db.update(_db.tracksUserdataTable)
                ..where((tbl) => tbl.trackId.equals(old.id)))
              .write(const TracksUserdataTableCompanion(removed: Value(true)));
        }
      }

      // ====== 清除受影响的专辑和艺术家中的孤儿 ======
      // 必须等所有曲目和关联关系更新完成后再判断，避免读取中间状态。
      await _pruneOrphans(candidateAlbumIds, candidateArtistIds);
    });
  }

  /// 物理删除曲目，并清理因此失去所有引用的专辑和艺术家。
  /// removed 曲目不会走这里，它们仍然保留在数据库中。
  Future<void> delete(List<String> sourceKeys) async {
    if (sourceKeys.isEmpty) return;
    await _db.transaction(() async {
      final trackRows = await (_db.select(
        _db.tracksTable,
      )..where((tbl) => tbl.sourceKey.isIn(sourceKeys))).get();
      // 目标曲目及其数据库 ID。
      final trackIds = trackRows.map((i) => i.id).toList();
      // 删除曲目后可能失去引用的专辑。
      final candidateAlbumIds = {for (final i in trackRows) ?i.albumId};

      final artistRows = await (_db.select(
        _db.trackArtistsTable,
      )..where((tbl) => tbl.trackId.isIn(trackIds))).get();
      final albumRows = await (_db.select(
        _db.albumsTable,
      )..where((tbl) => tbl.id.isIn(candidateAlbumIds))).get();
      // 删除曲目后可能失去引用的艺术家。包括曲目艺术家和专辑艺术家。
      final candidateArtistIds = {
        ...artistRows.map((i) => i.artistId),
        for (final i in albumRows) ?i.albumArtistId,
      };

      // 先删除曲目。trackArtists 是否级联删除取决于数据库外键定义。
      await (_db.delete(
        _db.tracksTable,
      )..where((tbl) => tbl.sourceKey.isIn(sourceKeys))).go();

      // 清理孤儿
      await _pruneOrphans(candidateAlbumIds, candidateArtistIds);
    });
  }

  /// 从数据库读取全部表，并组装成供 UI 和处理 Provider 使用的 TrackInfo。
  Future<List<TrackInfo>> _loadTracks() async {
    return await _db.transaction(() async {
      // 在同一个事务中读取所有相关表，保证组装过程使用一致快照。
      final trackRows = await _db.select(_db.tracksTable).get();

      final artistRows = await _db.select(_db.artistsTable).get();
      // TODO: [perf] 全量读 4 张表 + 每首曲目建对象 + searchKeyOf，全在 UI
      //   isolate 上，任何一张表变动（将来包括 playCount+1）都整个重来。先量一
      //   下耗时（Stopwatch），再决定拆“静态库数据/易变用户数据”或放 isolate。
      //   另：artistMap[x]! 每个艺术家查了 3–4 次（name/collation/searchKey），
      //   album.albumArtistId 也查了 4 次，先取出局部变量；Map 可用 {for (final
      //   e in rows) e.id: e}。
      final artistMap = Map.fromEntries(
        artistRows.map((e) => MapEntry(e.id, e)),
      );

      final albumRows = await _db.select(_db.albumsTable).get();
      final albumMap = Map.fromEntries(albumRows.map((e) => MapEntry(e.id, e)));

      final trackArtistRows = await (_db.select(
        _db.trackArtistsTable,
      )..orderBy([(tbl) => OrderingTerm.asc(tbl.position)])).get();
      // trackId → 按 position 排序后的 artistId 列表。
      var artistIdsByTrackId = <int, List<int>>{};
      for (final i in trackArtistRows) {
        artistIdsByTrackId.putIfAbsent(i.trackId, () => []).add(i.artistId);
      }

      final userdataRows = await _db.select(_db.tracksUserdataTable).get();
      final userdataByTrackId = Map.fromEntries(
        userdataRows.map((i) => MapEntry(i.trackId, i)),
      );

      // 将数据库行转换为领域模型，并在这里计算搜索键和 Collation。
      final result = trackRows.map((row) {
        var artistIds = artistIdsByTrackId[row.id] ?? [];

        final artists = artistIds.map((e) => artistMap[e]!.name).toList();
        final artistCollations = artistIds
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

        final userdata = userdataByTrackId[row.id];

        return TrackInfo(
          sourceKey: row.sourceKey,

          title: row.title,
          titleCollation: Collation(group: row.titleGroup, sort: row.titleSort),

          artists: artists,
          artistCollations: artistCollations,
          artistIds: artistIds,
          primaryArtistCollation: artistCollations.isEmpty
              ? collationOfNullable(null)
              : artistCollations.first,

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
          discNumber: row.discNumber,
          trackNumber: row.trackNumber,

          uri: row.uri,
          fileName: row.fileName,
          searchKey: searchKeyOf(searchKeyClips),

          sizeBytes: row.sizeBytes,
          duration: Duration(milliseconds: row.durationMs),
          editTime: row.editTime,

          trackGainUpdated: userdata?.trackGainUpdated ?? false,
          playCount: userdata?.playCount ?? 0,
          addTime: userdata?.addTime ?? DateTime.fromMillisecondsSinceEpoch(0),
          removed: userdata?.removed ?? false,
        );
      }).toList();

      return result;
    });
  }

  /// 监听曲目及其关联表的任意变化，并重新组装领域模型。
  Stream<List<TrackInfo>> watchTracks() {
    final controller = StreamController<List<TrackInfo>>();
    StreamSubscription<Set<TableUpdate>>? subscription;

    /// 标记当前正在加载
    var loading = false;

    /// 标记当前结果已过期，需要重新加载
    var dirty = false;
    var cancelled = false;

    Future<void> reload() async {
      dirty = true;
      if (loading) return; // 已经有人在干活，记一笔就走

      loading = true;
      while (dirty && !cancelled) {
        dirty = false; // 必须在加载之前清掉
        try {
          final result = await _loadTracks();
          if (!cancelled) controller.add(result);
        } catch (e, st) {
          if (!cancelled) controller.addError(e, st);
        }
      }
      loading = false;
    }

    controller.onListen = () {
      // 先订阅，避免漏掉首次加载期间的修改
      subscription = _db
          .tableUpdates(
            // TODO: 没有监听曲目用户数据表
            TableUpdateQuery.onAllTables([
              _db.tracksTable,
              _db.artistsTable,
              _db.albumsTable,
              _db.trackArtistsTable,
            ]),
          )
          .listen((_) => reload(), onError: controller.addError);
      reload(); // 首次加载
    };

    controller.onCancel = () {
      cancelled = true;
      return subscription?.cancel();
    };

    return controller.stream;
  }
}
