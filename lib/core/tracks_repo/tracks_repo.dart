import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:linglun/core/database/database.dart';
import 'package:linglun/core/processor/search/search_key_of.dart';
import 'package:linglun/core/text/collation.dart';
import 'package:linglun/core/tracks_repo/album_key_of.dart';
import 'package:linglun/core/tracks_repo/models/new_track_info.dart';
import 'package:linglun/core/tracks_repo/models/track_info.dart';
import 'package:linglun/core/text/collation_of.dart';

/// 曲目数据的统一访问入口。负责维护曲目、艺术家、专辑及其关联表之间的一致性。
/// 上层不直接操作这些表。
class TracksRepo {
  final LinglunDatabase _db;

  // 数据库需在使用时传入
  new(this._db);

  /// 按姓名查找艺术家，返回 ID，不存在时创建。
  /// 目前同名艺术家视为同一艺术家。
  Future<int> _findOrCreateArtist(String name) async {
    // 从艺术家表中按姓名 select 出结果
    // 由于 name 有 unique，结果只有一行
    final artist = await (_db.select(
      _db.artistsTable,
    )..where((tbl) => tbl.name.equals(name))).getSingleOrNull();

    // 如果 select 操作命中了（获取到了），就返回 select 结果行的 ID
    if (artist != null) return artist.id;

    // 看来要寻找的艺术家不在表中，因此现在创建该条目

    // 计算排序规则
    final collation = collationOf(name);

    // 在艺术家表插入新行
    final newArtist = await _db
        .into(_db.artistsTable)
        .insert(
          ArtistsTableCompanion.insert(
            name: name,
            nameGroup: collation.group,
            nameSort: collation.sort,
          ),
        );

    // 返回新行 ID
    return newArtist;
  }

  /// 按 albumKey 查找专辑，返回 ID，不存在时创建。
  Future<int> _findOrCreateAlbum(
    String title,
    String artist,
    int? artistId,
  ) async {
    // 计算 albumKey
    final albumKey = albumKeyOf(title, artist);

    // 从专辑表中按 albumKey select 出结果
    // 由于 albumKey 有 unique，结果只有一行
    final album = await (_db.select(
      _db.albumsTable,
    )..where((tbl) => tbl.albumKey.equals(albumKey))).getSingleOrNull();

    // 如果 select 操作命中了（获取到了），就返回 select 结果行的 ID
    if (album != null) return album.id;

    // 看来要寻找的艺术家不在表中，因此现在创建该条目

    // 计算排序规则
    final collation = collationOf(title);

    // 在专辑表插入新行
    final newAlbum = await _db
        .into(_db.albumsTable)
        .insert(
          AlbumsTableCompanion.insert(
            albumArtistId: Value(artistId),
            albumKey: albumKey,
            title: title,
            titleGroup: collation.group,
            titleSort: collation.sort,
          ),
        );

    // 返回新行 ID
    return newAlbum;
  }

  /// 清理候选集中的孤儿专辑和艺术家。
  /// 不全量扫描，只检查提前记录下的、本次关系变化影响到的候选 ID。
  /// 必须放在事务内使用。
  Future<void> _pruneOrphans(
    Set<int> candidateAlbumIds,
    Set<int> candidateArtistIds,
  ) async {
    // 先复制，避免意外修改调用方持有的集
    final albumIdsToCheck = Set<int>.from(candidateAlbumIds);
    final artistIdsToCheck = Set<int>.from(candidateArtistIds);

    // ====== 清孤儿专辑 ======
    // 即在候选 albumIdsToCheck 中找到不再被任何曲目引用者，删除对应行。

    // 先判断非空避免做无用功
    if (albumIdsToCheck.isNotEmpty) {
      // 从专辑表中按专辑 ID select 出专辑的专辑艺术家。
      final candidateAlbums = await (_db.select(
        _db.albumsTable,
      )..where((tbl) => tbl.id.isIn(albumIdsToCheck))).get();
      // 然后加入候选 artistIdsToCheck 中，以备下一步检查。
      // 这是因为若专辑随后被删除，
      // 这些专辑艺术家可能因此失去最后一个引用而变成孤儿艺术家。
      artistIdsToCheck.addAll(
        candidateAlbums.map((i) => i.albumArtistId).whereType<int>(),
      );

      // 使用 selectOnly 而非 select：
      // - selectOnly 要靠显式调用 addColumns([...]) 指定返回列，只查询这些列，
      //   返回类型是 TypedResult（投影行）。
      // - select 会把不需要的列也一并查出来。

      // distinct: true 等价于 SQL 的 SELECT DISTINCT，
      // 即让数据库在结果集层面先去重，减少从 SQL 传到 Dart 的行数和 I/O

      // 布置待查询的事务：
      // 在曲目表中找出专辑 ID 位于当前查询块内的曲目行，仅查询行的专辑 ID 列
      // 目的是过滤出仍然被曲目引用的专辑的 ID
      final query = _db.selectOnly(_db.tracksTable, distinct: true)
        ..addColumns([_db.tracksTable.albumId])
        ..where(_db.tracksTable.albumId.isIn(albumIdsToCheck));
      // 执行查询
      final rows = await query.get();
      // 提取仍被引用的专辑 ID
      final stillUsedAlbumIds = rows
          .map(
            (i) =>
                // row.read(col) 是 TypedResult 提供的按列读取方法
                i.read(_db.tracksTable.albumId),
          )
          .whereType<int>()
          .toSet();

      // 候选专辑和仍被引用者的差集即待删除项
      final albumsIdsToDel = albumIdsToCheck.difference(stillUsedAlbumIds);

      // 在专辑表中删除
      await (_db.delete(
        _db.albumsTable,
      )..where((tbl) => tbl.id.isIn(albumsIdsToDel))).go();
    }

    // ====== 清孤儿艺术家 ======
    // 即在候选 artistId 中找到
    // 既不在曲目艺术家关系表中
    // 也不是任何专辑的 albumArtistId 者，删除对应行。

    // 先判断非空避免做无用功
    if (artistIdsToCheck.isNotEmpty) {
      // 布置待查询的事务：
      // 在曲目艺术家关系表中找出艺术家 ID 位于当前查询块内的曲目行，仅查询行的艺术家 ID 列
      // 目的是过滤出仍然被曲目引用的艺术家的 ID
      final stillUsedArtistIdsQuery =
          _db.selectOnly(_db.trackArtistsTable, distinct: true)
            ..addColumns([_db.trackArtistsTable.artistId])
            ..where(_db.trackArtistsTable.artistId.isIn(artistIdsToCheck));
      // 执行查询
      final stillUsedArtistIdsRows = (await stillUsedArtistIdsQuery.get());
      // 提取仍被曲目引用的艺术家 ID
      final stillUsedArtistIds = stillUsedArtistIdsRows
          .map((i) => i.read(_db.trackArtistsTable.artistId))
          .whereType<int>()
          .toSet();

      // 布置待查询的事务：
      // 在专辑表中找出专辑艺术家 ID 位于当前查询块内的专辑行，仅查询行的专辑艺术家 ID 列
      // 目的是过滤出仍然被曲目引用的专辑艺术家的 ID
      final stillUsedAlbumArtistIdsQuery =
          _db.selectOnly(_db.albumsTable, distinct: true)
            ..addColumns([_db.albumsTable.albumArtistId])
            ..where(_db.albumsTable.albumArtistId.isIn(artistIdsToCheck));
      // 执行查询
      final stillUsedAlbumArtistIdsRows = (await stillUsedAlbumArtistIdsQuery
          .get());
      // 提取仍被曲目引用的专辑艺术家 ID
      final stillUsedAlbumArtistIds = stillUsedAlbumArtistIdsRows
          .map((i) => i.read(_db.albumsTable.albumArtistId))
          .whereType<int>()
          .toSet();

      // 艺术家同时可能被曲目艺术家关系和专辑艺术家字段引用
      // 两种引用都不存在时方可删除
      final artistIdsToDel = artistIdsToCheck.difference({
        ...stillUsedArtistIds,
        ...stillUsedAlbumArtistIds,
      });
      // 在艺术家表中删除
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
  /// [parsed] 是新解析或重新解析成功的曲目。
  /// [skippedUrisBySourceKey] 是文件未变化、只需更新 URI 的曲目。
  /// [missedSourceKeys] 是本次扫描没有发现、需要标记为 removed 的曲目。
  Future<void> update({
    required List<NewTrackInfo> parsed,
    required Map<String, String> skippedUrisBySourceKey,
    required List<String> missedSourceKeys,
  }) async {
    // 创建事务
    await _db.transaction(() async {
      // 记录本次关系变化可能影响到的专辑旧艺术家 ID，供后续检查孤儿项
      final candidateAlbumIds = <int>{};
      final candidateArtistIds = <int>{};

      // ====== 处理本次重新解析成功的曲目 ======
      for (final parsedTrack in parsed) {
        // 供记录艺术家 ID
        var artistIds = <int>[];
        int? albumArtistId;

        // 供记录专辑 ID
        int? albumId;

        // 供记录曲目 ID
        int trackId;

        // ====== 事前准备：确保曲目的艺术家和专辑存在 ======

        // 分别确保曲目的每位艺术家和专辑艺术家都已入库，并记录 ID
        for (var i = 0; i < parsedTrack.artists.length; i++) {
          artistIds.add(await _findOrCreateArtist(parsedTrack.artists[i]));
        }
        if (parsedTrack.albumArtist != null) {
          albumArtistId = await _findOrCreateArtist(parsedTrack.albumArtist!);
        }

        // 根据 albumKey 确定曲目专辑已入库，并记录 ID
        if (parsedTrack.album != null) {
          albumId = await _findOrCreateAlbum(
            parsedTrack.album!,
            parsedTrack.albumArtist ?? '',
            albumArtistId,
          );
        }

        // ====== 正式处理曲目 ======

        // 在曲目表中按 sourceKey select 出对应的旧曲目
        final existingTrack =
            await (_db.select(_db.tracksTable)
                  ..where((tbl) => tbl.sourceKey.equals(parsedTrack.sourceKey)))
                .getSingleOrNull();

        // 计算排序规则
        final titleCollation = collationOf(parsedTrack.title);

        // 旧曲目不存在，说明当前正在处理新曲目
        if (existingTrack == null) {
          // 在曲目表插入新行
          trackId = await _db
              .into(_db.tracksTable)
              .insert(
                TracksTableCompanion.insert(
                  uri: parsedTrack.uri,
                  sourceKey: parsedTrack.sourceKey,
                  fileName: parsedTrack.fileName,

                  title: parsedTrack.title,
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

          // 初始化曲目的数据行
          await _db
              .into(_db.tracksUserdataTable)
              .insert(
                TracksUserdataTableCompanion.insert(
                  trackId: trackId,

                  // 新曲目，所有数据为初始状态
                  trackGainUpdated: false,
                  playCount: 0,
                  addTime: DateTime.now(),
                  removed: false,
                ),
              );
        } else {
          // 更新曲目行
          await (_db.update(
            _db.tracksTable,
          )..where((tbl) => tbl.id.equals(existingTrack.id))).write(
            TracksTableCompanion(
              uri: Value(parsedTrack.uri),
              sourceKey: Value(parsedTrack.sourceKey),
              fileName: Value(parsedTrack.fileName),

              title: Value(parsedTrack.title),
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

          // 处理曲目数据行
          await (_db.update(
            _db.tracksUserdataTable,
          )..where((tbl) => tbl.trackId.equals(existingTrack.id))).write(
            const TracksUserdataTableCompanion(
              // 已写入的增益标签和曲目响度都可能变化，因此丢弃增益计算状态和移除状态
              trackGainUpdated: Value(false),
              // 扫描到了，说明曲目存在，移除状态置假
              removed: Value(false),
            ),
            // 保留播放次数和首次入库时间不变，此二者属于用户数据
          );

          trackId = existingTrack.id;

          // 记录专辑变化者以备后续清理
          if (existingTrack.albumId != null) {
            candidateAlbumIds.add(existingTrack.albumId!);
          }
        }

        // ====== 后续事务：处理艺术家的顺序和内容变化 ======

        // 在曲目艺术家关联表中按曲目 ID select 出当前曲目原有的关联行
        final existingArtistRows =
            await ((_db.select(_db.trackArtistsTable)
                    ..where((tbl) => tbl.trackId.equals(trackId)))
                  // 艺术家是有序的
                  ..orderBy([(tbl) => OrderingTerm.asc(tbl.position)]))
                .get();

        // 当前曲目原有的艺术家 ID
        final existingArtistIds = existingArtistRows
            .map((e) => e.artistId)
            .toList();

        // 记录艺术家变化者以备清理
        candidateArtistIds.addAll(existingArtistIds);

        // 只有艺术家顺序或内容发生变化时，才重建关联表
        // 艺术家是有序的，顺序也属于数据
        if (!listEquals(existingArtistIds, artistIds)) {
          // 删除旧的曲目艺术家关系
          await (_db.delete(
            _db.trackArtistsTable,
          )..where((tbl) => tbl.artistId.isIn(existingArtistIds))).go();

          // 按当前顺序插入新的曲目艺术家关系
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

      // ====== 处理文件未变化的曲目 ======
      for (final pair in skippedUrisBySourceKey.entries) {
        final sourceKey = pair.key;
        final uri = pair.value;

        // 从曲目表中按 sourceKey select 出已存在的曲目行
        final existing = await (_db.select(
          _db.tracksTable,
        )..where((tbl) => tbl.sourceKey.equals(sourceKey))).getSingleOrNull();

        // 基本不可能找不到，但要处理一下
        if (existing == null) continue;

        // 更新曲目数据
        await (_db.update(
          _db.tracksTable,
        )..where((tbl) => tbl.id.equals(existing.id))).write(
          TracksTableCompanion(
            // 更新 uri，因为 Android 可能出现这样的情况：
            // 文件相同，发起扫描的父目录不同，导致 uri 不同
            uri: Value(uri),
          ),
        );

        // 更新用户数据
        await (_db.update(
          _db.tracksUserdataTable,
        )..where((tbl) => tbl.trackId.equals(existing.id))).write(
          const TracksUserdataTableCompanion(
            // 扫描到了，因此移除状态置假
            removed: Value(false),
          ),
        );
      }

      // ====== 处理本次没扫描到的已有曲目 ======
      for (final sourceKey in missedSourceKeys) {
        // 从曲目表中按 sourceKey select 出旧的曲目行
        final old = await (_db.select(
          _db.tracksTable,
        )..where((tbl) => tbl.sourceKey.equals(sourceKey))).getSingleOrNull();

        // 基本不可能找不到，但要处理一下
        if (old == null) continue;

        // 更新用户数据
        await (_db.update(
          _db.tracksUserdataTable,
        )..where((tbl) => tbl.trackId.equals(old.id))).write(
          const TracksUserdataTableCompanion(
            // 此次扫描丢失，因此移除状态置真
            removed: Value(true),
          ),
        );
      }

      // ====== 清除孤儿专辑和艺术家 ======
      await _pruneOrphans(candidateAlbumIds, candidateArtistIds);
    });
  }

  /// 删除（而非移除）曲目的所有数据，并清理因此失去所有引用的专辑和艺术家
  Future<void> delete(List<String> sourceKeys) async {
    // 判空，防止无用功
    if (sourceKeys.isEmpty) return;

    // 创建事务
    await _db.transaction(() async {
      // 在曲目表中按 sourceKey select 出目标行
      final trackRows = await (_db.select(
        _db.tracksTable,
      )..where((tbl) => tbl.sourceKey.isIn(sourceKeys))).get();
      // 目标曲目 ID
      final trackIds = trackRows.map((i) => i.id).toList();

      // 删除曲目后可能失去引用的专辑
      final candidateAlbumIds = {for (final i in trackRows) ?i.albumId};

      // 在曲目艺术家关系表中按曲目 ID select 出关系行
      final artistRows = await (_db.select(
        _db.trackArtistsTable,
      )..where((tbl) => tbl.trackId.isIn(trackIds))).get();
      // 删除曲目后可能失去引用的艺术家
      final candidateArtistIds = {...artistRows.map((i) => i.artistId)};

      // 删除目标曲目数据，用户数据表中对应行被级联删除
      await (_db.delete(
        _db.tracksTable,
      )..where((tbl) => tbl.sourceKey.isIn(sourceKeys))).go();

      // 清理孤儿
      await _pruneOrphans(candidateAlbumIds, candidateArtistIds);
    });
  }

  /// 从数据库读取全部表并组装，供 UI 读取
  Future<List<TrackInfo>> _loadTracks() async {
    // 创建事务，保证读取过程中数据一致
    return await _db.transaction(() async {
      // 先读出四张表
      final trackRows = await _db.select(_db.tracksTable).get();
      final userdataRows = await _db.select(_db.tracksUserdataTable).get();
      final artistRows = await _db.select(_db.artistsTable).get();
      final trackArtistRows = await (_db.select(
        _db.trackArtistsTable,
      )..orderBy([(tbl) => OrderingTerm.asc(tbl.position)])).get();
      final albumRows = await _db.select(_db.albumsTable).get();

      // TODO: [perf] artistsById[x]! 每个艺术家查了 3–4 次（name/collation/searchKey），
      //   album.albumArtistId 也查了 4 次，先取出局部变量。

      // 建立映射，便于：
      // 通过 ID 取艺术家
      final artistsById = {for (final i in artistRows) i.id: i};
      // 通过 ID 取专辑
      final albumsById = {for (final i in albumRows) i.id: i};
      // 通过曲目 ID 取有序的艺术家 ID 列表
      var artistIdsByTrackId = <int, List<int>>{};
      for (final i in trackArtistRows) {
        artistIdsByTrackId.putIfAbsent(i.trackId, () => []).add(i.artistId);
      }
      // 通过曲目 ID 取曲目用户数据
      final userdataByTrackId = {for (final i in userdataRows) i.trackId: i};

      // 将数据库行转换为领域模型，并在这里计算搜索键和 Collation。
      final result = trackRows.map((row) {
        // 当前曲目的：
        // 艺术家 ID 列表
        final artistIds = artistIdsByTrackId[row.id] ?? [];
        // 艺术家列表
        final artists = artistIds.map((e) => artistsById[e]!.name).toList();
        // 艺术家排序规则列表
        final artistCollations = artistIds
            .map(
              (i) => Collation(
                group: artistsById[i]!.nameGroup,
                sort: artistsById[i]!.nameSort,
              ),
            )
            .toList();
        // 专辑
        final album = albumsById[row.albumId];
        // 搜索键
        final searchKey = searchKeyOf([
          // 对标题
          SearchKeyClip(text: row.title, sort: row.titleSort),
          // 对艺术家
          for (final i in artistIds)
            SearchKeyClip(
              text: artistsById[i]!.name,
              sort: artistsById[i]!.nameSort,
            ),
          // 对专辑
          if (album != null)
            SearchKeyClip(text: album.title, sort: album.titleSort),
        ]);
        // 用户数据
        final userdata = userdataByTrackId[row.id];

        // 组装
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
              : artistsById[album.albumArtistId]?.name,
          albumArtistCollation:
              (album == null || artistsById[album.albumArtistId] == null)
              ? collationOfNullable(null)
              : Collation(
                  group: artistsById[album.albumArtistId]!.nameGroup,
                  sort: artistsById[album.albumArtistId]!.nameSort,
                ),
          albumKey: album?.albumKey,
          discNumber: row.discNumber,
          trackNumber: row.trackNumber,

          uri: row.uri,
          fileName: row.fileName,
          searchKey: searchKey,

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
