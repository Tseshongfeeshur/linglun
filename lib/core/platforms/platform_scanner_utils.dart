import 'dart:io';

import 'package:linglun/core/platforms/android_scanner_utils.dart';
import 'package:linglun/core/platforms/linux_scanner_utils.dart';

/// 平台相关的文件操作：遍历目录、读标签、选择目录。
/// 各平台一个实现，TrackScanner 只保留一份平台无关的逻辑。
abstract class PlatformFileUtils {
  // 弹出系统的"选择文件夹"；返回目录的路径/URI，取消返回 null。
  Future<String?> getDirectory();
  // 系统的"音乐目录"（用于来源页的默认勾选项）；没有则 path 为 null。
  Future<({String name, String? path})> getPlatformMusicPath();
}

PlatformFileUtils createPlatformFileUtils() {
  if (Platform.isLinux) {
    return LinuxFileUtils();
  } else if (Platform.isAndroid) {
    return AndroidFileUtils();
  } else {
    throw UnsupportedError(
      'platform not supported: ${Platform.operatingSystem}',
    );
  }
}
