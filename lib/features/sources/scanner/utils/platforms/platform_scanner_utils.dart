import 'dart:io';

import 'package:linglun/features/sources/scanner/simple_tag.dart';
import 'package:linglun/features/sources/scanner/events/discover_event.dart';
import 'package:linglun/features/sources/scanner/utils/platforms/android_scanner_utils.dart';
import 'package:linglun/features/sources/scanner/utils/platforms/linux_scanner_utils.dart';

/// 平台相关的文件操作：遍历目录、读标签、选择目录。
/// 各平台一个实现，TrackScanner 只保留一份平台无关的逻辑。
abstract class PlatformScannerUtils {
  // 递归列出 rootUris 下的所有文件（不过滤扩展名，过滤在 TrackScanner 里做），
  // 以 FileDiscoveredFinish 结束；单个目录/文件出错只发 FileDiscoveredError，不中断。
  Stream<DiscoverEvent> discover(Set<String> rootUris);
  // 读取标签；读不了就抛异常（由 TrackScanner 转成 TrackParsedError）。
  Future<SimpleTag> parse(FileDiscovered item);
  // 从 Uri 拿到显示/排序友好的 SourceKey。
  String getSourceKeyFromUri(String uri);
}

PlatformScannerUtils createPlatformScannerUtils() {
  if (Platform.isLinux) {
    return LinuxScannerUtils();
  } else if (Platform.isAndroid) {
    return AndroidScannerUtils();
  } else {
    throw UnsupportedError(
      'platform not supported: ${Platform.operatingSystem}',
    );
  }
}
