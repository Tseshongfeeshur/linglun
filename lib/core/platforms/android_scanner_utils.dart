import 'package:linglun/core/platforms/platform_scanner_utils.dart';
import 'package:saf_util/saf_util.dart';

/// Android 实现：走 SAF（存储访问框架）目录授权，不用
/// MANAGE_EXTERNAL_STORAGE，也不走 MediaStore。
/// 读标签直接把 content:// URI 交给 TagLib，避免把大文件整个读进内存。
class AndroidFileUtils extends PlatformFileUtils {
  @override
  Future<String?> getDirectory() async {
    final safUtil = SafUtil();
    final result = await safUtil.pickDirectory(
      writePermission: true,
      persistablePermission: true,
    );
    return result?.uri;
  }

  @override
  Future<({String name, String? path})> getPlatformMusicPath() async {
    // Android 没有可直接遍历的"系统音乐目录"（统一走 SAF 授权），
    // 返回 null，来源页就不显示这一项。
    return (name: '', path: null);
  }
}
