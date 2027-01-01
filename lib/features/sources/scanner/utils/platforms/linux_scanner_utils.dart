import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:linglun/features/sources/scanner/events/discover_event.dart';
import 'package:linglun/features/sources/scanner/simple_tag.dart';
import 'package:linglun/features/sources/scanner/utils/platforms/platform_scanner_utils.dart';
import 'package:linglun/features/sources/scanner/utils/read_simple_tag.dart';
import 'package:path/path.dart' as p;

/// Linux 实现：直接用 dart:io 遍历目录，路径即 uri，也即 sourceKey。
class LinuxScannerUtils extends PlatformScannerUtils {
  @override
  Stream<DiscoverEvent> discover(Set<String> rootUris) async* {
    for (final uri in rootUris) {
      final dir = Directory(uri);
      // 遍历中遇到无权限的子目录时 list 流会发出错误。这里不让它中断整个遍历，
      // 而是先记下来：handleError 的回调里不能 yield，所以等当前根目录遍历完
      // 再统一发出（因此错误不是实时出现在进度界面上的）。
      final errors = <FileDiscoveredError>[];

      await for (final item
          in dir.list(followLinks: false, recursive: true).handleError((
            Object e,
          ) {
            if (e is FileSystemException) {
              errors.add(
                FileDiscoveredError(uri: e.path ?? uri, detail: e.message),
              );
            } else {
              throw Exception(e);
            }
          })) {
        // TODO: followLinks:false 时，符号链接（指向文件或目录的）会以 Link 类型
        // 出现，被这里过滤掉——即软链接的歌曲/目录不会被扫描（~/Music 里常有
        // 指向 NAS/其他盘的软链接）。要支持就得处理 Link（并防止环）。
        if (item is! File) continue;

        FileStat? stat;
        try {
          stat = await item.stat();
        } catch (error, stack) {
          debugPrintStack(stackTrace: stack, label: error.toString());
          yield FileDiscoveredError(uri: item.path, detail: error.toString());
          continue;
        }
        if (stat.type == FileSystemEntityType.notFound) {
          yield FileDiscoveredError(
            uri: item.path,
            detail: 'file stat unavailable',
          );
          continue;
        }
        yield FileDiscovered(
          uri: item.absolute.path,
          sourceKey: item.absolute.path,
          name: p.basename(item.path),
          sizeBytes: stat.size,
          editTime: stat.modified,
        );
      }
      for (final error in errors) {
        yield error;
      }
    }
    yield FileDiscoveredFinish();
  }

  @override
  Future<SimpleTag> parse(FileDiscovered item) async {
    return readSimpleTag(item.uri);
  }

  @override
  String getSourceKeyFromUri(String uri) {
    return uri;
  }
}
