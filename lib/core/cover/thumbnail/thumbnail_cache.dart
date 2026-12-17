import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:linglun/core/cover/thumbnail/thumbnail_result.dart';
import 'package:linglun/core/utils/task_limiter.dart';
import 'package:path/path.dart' as p;
import 'package:crypto/crypto.dart';
import 'package:flutter_taglib/flutter_taglib.dart';
import 'package:linglun/core/tracks_repo/track_info.dart';
import 'package:path_provider/path_provider.dart';

class ThumbnailCache {
  /// 内存缓存
  final _memory = <String, ThumbnailResult>{};

  /// 连续失败次数
  final _failedMemory = <String, int>{};

  /// 最大失败次数
  static const _maxFailingCount = 5;
  void _addFailingCount(String key) {
    if (_failedMemory.containsKey(key)) {
      _failedMemory[key] = _failedMemory[key]! + 1;
    } else {
      _failedMemory[key] = 1;
    }
  }

  // 任务节流器
  static final _limiter = TaskLimiter(maxRunning: 2);

  String keyOf(TrackInfo track) {
    return track.albumKey ?? track.sourceKey;
  }

  String _hashOf(String key) {
    // TODO: 旧文件被更新后，旧 key 命名的缓存文件需要删除
    return md5.convert(utf8.encode(key)).toString();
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
    } catch (error, stack) {
      debugPrintStack(stackTrace: stack, label: error.toString());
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
    } catch (error, stack) {
      debugPrintStack(stackTrace: stack, label: error.toString());
      return null;
    } finally {
      codec.dispose();
    }
  }

  /// 从文件获取缩略图
  Future<ThumbnailResult> _createThumbnailFromTag(
    String hash,
    TrackInfo track,
  ) async {
    final file = await TagLibFile.openAsync(track.uri);
    // 若读取文件失败
    if (file == null) {
      // 文件读取失败不写入缓存，因为下次重新读取可能成功
      // 但在外层内存中计数
      return ThumbnailFailed();
    }

    try {
      if (file.hasCover) {
        final data = file.coverData;
        final thumbnail = await _toThumbnail(data);
        if (thumbnail == null) {
          // 没有封面的情况下写入缓存
          await _saveCoverToCache(hash, null);
          return ThumbnailNone();
        }

        final saved = await _saveCoverToCache(hash, thumbnail);
        return ThumbnailFound(saved);
      } else {
        // 没有封面的情况下写入缓存
        await _saveCoverToCache(hash, null);
        return ThumbnailNone();
      }
    } finally {
      file.close();
    }
  }

  /// 根据 key 加载封面，用来在被调用处去重
  Future<ThumbnailResult> _loadOrCreate(TrackInfo track) async {
    final key = keyOf(track);

    // 先查失败次数，够多则直接失败
    if ((_failedMemory[key] ?? 0) >= _maxFailingCount) return ThumbnailFailed();

    final hash = _hashOf(key);

    // 尝试命中缓存
    final file = await _cacheFileOf(hash);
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
    return _limiter.run(() => _createThumbnailFromTag(hash, track));
  }

  /// 去重
  final _tasks = <String, Future<ThumbnailResult>>{};

  /// 获取封面并写入内存
  Future<ThumbnailResult> _loadAndRemember(TrackInfo track) async {
    final key = keyOf(track);
    try {
      final result = await _loadOrCreate(track);
      if (result is! ThumbnailFailed) {
        // 非失败，写入内存并清空失败计数
        _memory[key] = result;
        _failedMemory.remove(key);
      } else {
        // 失败，计数
        _addFailingCount(key);
      }
      return result;
    } catch (error, stack) {
      debugPrintStack(stackTrace: stack, label: error.toString());
      _addFailingCount(key);
      return ThumbnailFailed();
    } finally {
      _tasks.remove(key);
    }
  }

  /// 通过缓存或者读取标签获取封面
  Future<ThumbnailResult> get(TrackInfo track) {
    final key = keyOf(track);

    if (_tasks.containsKey(key)) return _tasks[key]!;
    return _tasks[key] = _loadAndRemember(track);
  }

  /// 通过读内存同步地获取已知封面
  ThumbnailResult? peek(TrackInfo track) {
    // 查内存缓存
    return _memory[keyOf(track)];
  }
}
