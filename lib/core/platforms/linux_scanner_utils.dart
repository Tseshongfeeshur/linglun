import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:linglun/core/platforms/platform_scanner_utils.dart';
import 'package:path/path.dart' as p;

/// Linux 实现：直接用 dart:io 遍历目录，路径即 uri，也即 sourceKey。
class LinuxFileUtils extends PlatformFileUtils {
  @override
  Future<String?> getDirectory() async {
    final uri = await FilePicker.pickDirectory();
    return uri?.toFilePath();
  }

  @override
  Future<({String name, String? path})> getPlatformMusicPath() async {
    // 在 sh 里 source ~/.config/user-dirs.dirs（其中的 $HOME 会被展开），
    // 再打印 XDG_MUSIC_DIR。
    final result = await Process.run('sh', [
      '-c',
      '. "\$HOME/.config/user-dirs.dirs"; printf "%s" "\$XDG_MUSIC_DIR"',
    ]);

    if (result.exitCode != 0) {
      return (
        name: 'XDG 音乐目录',
        // TODO: [clean] HOME 取不到时回退到 /root 没有道理；返回 path: null（
        //   来源页不显示这一项）更合理。
        path: p.join(Platform.environment['HOME'] ?? '/root', 'Music'),
      );
    }

    final path = (result.stdout as String).trim();
    return (name: 'XDG 音乐目录', path: path.isNotEmpty ? path : null);
  }
}
