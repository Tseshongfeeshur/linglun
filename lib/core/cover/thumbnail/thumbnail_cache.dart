import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:linglun/core/cover/thumbnail/thumbnail_result.dart';
import 'package:linglun/core/utils/task_limiter.dart';
import 'package:path/path.dart' as p;
import 'package:crypto/crypto.dart';
import 'package:flutter_taglib/flutter_taglib.dart';
import 'package:linglun/core/tracks_repo/track_info.dart';
import 'package:path_provider/path_provider.dart';

// TODO: [naming] 类已改名 ThumbnailCache，但方法/provider 还叫
//   coverThumbnailKeyOf / getCoverThumbnail / peekCoverThumbnail /
//   coverCacheProvider → keyOf / get / peek / thumbnailCacheProvider。
class ThumbnailCache {
  // 内存缓存
  final _memory = <String, ThumbnailResult>{};
  static final _limiter = TaskLimiter(maxRunning: 2);

  // TODO: [perf] 每次调用都对 albumKey 算 md5。内存 Map 直接用 albumKey 字符
  //   串当 key 即可，md5 只在生成磁盘文件名时算一次（或在 _loadTracks 里算好
  //   存进 TrackInfo）。
  String coverThumbnailKeyOf(TrackInfo track) {
    // TODO: 旧文件被更新后，旧 coverKey 命名的缓存文件需要删除
    // FIXME: [bug] 没有专辑的曲目 albumKey == null → 全部共用 md5('') 这一个
    //   缓存文件/内存条目：第一首被解析的曲目的封面（或“无封面”标记）会显示给
    //   所有无专辑曲目。无专辑时应退回按曲目自身（sourceKey）生成 key。曲库页
    //   、艺术家页都会受影响。
    final source = track.albumKey;
    return md5.convert(utf8.encode(source ?? '')).toString();
  }

  Directory? _coverCacheDir;
  Future<Directory> _getCoverCacheDir() async {
    if (_coverCacheDir != null) return _coverCacheDir!;

    final cacheDir = await getApplicationCacheDirectory();
    final coverCachePath = p.join(cacheDir.path, 'covers');
    final coverCacheDir = await Directory(coverCachePath)
        .create(recursive: true);

    _coverCacheDir = coverCacheDir;
    return coverCacheDir;
  }

  Future<File> _cacheFileOf(String fileName) async {
    final dir = await _getCoverCacheDir();
    final file = File(p.join(dir.path, fileName));

    return file;
  }

  Future<File> _saveCoverToCache(String fileName, Uint8List? data) async {
    final dir = await _getCoverCacheDir();
    // TODO: 清理 .tmp 文件
    final file = File(p.join(dir.path, '$fileName.tmp'));

    if (data == null) {
      await file.writeAsString('');
    } else {
      await file.writeAsBytes(data);
    }

    return await file.rename(p.join(dir.path, fileName));
  }

  /// 大图转缩略图
  Future<Uint8List?> _toThumbnail(Uint8List? data) async {
    if (data == null) {
      return null;
    }

    ui.Codec? codec;
    try {
      codec = await ui.instantiateImageCodec(data, targetWidth: 300);
    } catch (e) {
      return null;
    }
    try {
      // 取出解码后的帧
      final frame = await codec.getNextFrame();
      final image = frame.image;

      try {
        // 导出为字节
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        if (byteData == null) {
          return null;
        }

        final data = byteData.buffer.asUint8List(
          byteData.offsetInBytes,
          byteData.lengthInBytes,
        );
        return data;
      } finally {
        image.dispose();
      }
    } catch (e) {
      return null;
    } finally {
      codec.dispose();
    }
  }

  /// 从文件获取缩略图
  Future<ThumbnailResult> _createThumbnailFromTag(
    String key,
    TrackInfo track,
  ) async {
    // TODO: [perf] 同步 open + 同步 coverData 在 UI isolate 上读文件（SAF/大
    //   图时会掉帧，你之前扫描弹窗卡顿就是同步 open）。cover_provider.dart 用
    //   的是 openAsync，这里统一。
    final file = TagLibFile.open(track.uri);
    // 若读取文件失败
    if (file == null) {
      // 文件读取失败不写入缓存，因为下次重新读取可能成功
      return ThumbnailFailed();
    }

    try {
      if (file.hasCover) {
        final data = file.coverData;
        final thumbnail = await _toThumbnail(data);
        if (thumbnail == null) {
          // 没有封面的情况下写入缓存
          await _saveCoverToCache(key, null);
          return ThumbnailNone();
        }

        final saved = await _saveCoverToCache(key, thumbnail);
        return ThumbnailFound(saved);
      } else {
        // 没有封面的情况下写入缓存
        await _saveCoverToCache(key, null);
        return ThumbnailNone();
      }
    } finally {
      file.close();
    }
  }

  /// 根据 key 加载封面，用来在被调用处去重
  Future<ThumbnailResult> _loadOrCreate(String key, TrackInfo track) async {
    // 尝试命中缓存
    final file = await _cacheFileOf(key);
    final stat = await file.stat();

    // 命中
    if (stat.type == FileSystemEntityType.file) {
      final coverSize = stat.size;
      // 若无封面，则返回空
      if (coverSize == 0) {
        // 没有封面
        return ThumbnailNone();
      }

      // 否则返回图片文件
      return ThumbnailFound(file);
    }

    // 未命中，读取文件并缓存，用 Limiter 节流
    return _limiter.run(() => _createThumbnailFromTag(key, track));
  }

  /// 去重
  final _tasks = <String, Future<ThumbnailResult>>{};

  /// 获取封面并写入内存
  Future<ThumbnailResult> _loadAndRemember(String key, TrackInfo track) async {
    try {
      final result = await _loadOrCreate(key, track);
      // TODO: [perf] Failed 不入内存缓存 → 列表来回滚动时同一个坏文件会反复触
      //   发 TagLib open。可加失败次数上限/短 TTL。
      // 非失败才写入内存
      if (result is! ThumbnailFailed) _memory[key] = result;
      return result;
    } finally {
      _tasks.remove(key);
    }
  }

  /// 通过缓存或者读取标签获取封面
  Future<ThumbnailResult> getCoverThumbnail(TrackInfo track) {
    final key = coverThumbnailKeyOf(track);

    if (_tasks.containsKey(key)) return _tasks[key]!;
    return _tasks[key] = _loadAndRemember(key, track);
  }

  /// 通过读内存同步地获取已知封面
  ThumbnailResult? peekCoverThumbnail(TrackInfo track) {
    final key = coverThumbnailKeyOf(track);
    // 查内存缓存
    return _memory[key];
  }
}
