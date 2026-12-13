import 'package:linglun/core/layout/window_layout.dart';
import 'package:linglun/core/platforms/platform_scanner_utils.dart';
import 'package:linglun/features/sources/sources_provider.dart';
import 'package:linglun/core/drawer/drawer_menu_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linglun/features/sources/scanner/utils/platforms/platform_scanner_utils.dart';
import 'package:linglun/core/widgets/show_snack_bar.dart';
import 'package:linglun/features/sources/widgets/show_scanning_dialog.dart';
import 'package:path/path.dart' as p;

/// 歌曲来源页：勾选扫描哪些目录（系统音乐目录 + 自定义目录），
class Sources extends ConsumerStatefulWidget {
  final bool? hideDrawerButton;
  const new({super.key, this.hideDrawerButton});

  @override
  ConsumerState<Sources> createState() => _TrackSourcesState();
}

class _TrackSourcesState extends ConsumerState<Sources> {
  // TODO: [naming] 两个平台抽象：PlatformFileUtils（core/platforms）和
  //   PlatformScannerUtils（features/.../platforms）。core/platforms 下的
  //   *_scanner_utils.dart 里放的却是 *FileUtils 类（文件名与类名对不上），还
  //   和 features 下的同名文件撞名，本文件同时 import 了两个
  //   platform_scanner_utils.dart。core 下的改名 *_file_utils.dart。
  late PlatformFileUtils fileUtils;
  late PlatformScannerUtils scannerUtils;
  ({String name, String? path}) platformPath = (name: '', path: null);

  // FIXME: [bug] await 之后直接 setState，没有 mounted 检查（页面在等待期间被
  //   销毁会抛异常）；sourceRepo.insert 没 await。
  Future<void> initPlatformPath() async {
    // 获取
    final result = await fileUtils.getPlatformMusicPath();
    setState(() => platformPath = (name: result.name, path: result.path));
    final sources = await ref.read(sourcesProvider.future);

    // 若获取到且表中不含，则更新表
    if (result.path != null && !sources.containsKey(result.path)) {
      final sourceRepo = ref.read(sourcesRepoProvider);
      sourceRepo.insert(result.path!, false);
    }
  }

  @override
  void initState() {
    super.initState();
    fileUtils = createPlatformFileUtils();
    scannerUtils = createPlatformScannerUtils();
    initPlatformPath();
  }

  @override
  Widget build(BuildContext context) {
    final sources = ref.watch(sourcesProvider);
    final sourceRepo = ref.read(sourcesRepoProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        leading:
            (context.layout == WindowLayout.phone &&
                widget.hideDrawerButton != true)
            ? const DrawerMenuButton()
            : null,
        title: const Text('歌曲来源'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: sources.when(
            data: (data) => ListView(
              children: [
                if (platformPath.path != null)
                  Column(
                    children: [
                      ListTile(
                        minTileHeight: 0,
                        minVerticalPadding: 0,
                        title: Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            '系统媒体库',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface
                                  .withAlpha(180),
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      CheckboxListTile(
                        secondary: const Icon(Icons.folder_special),
                        title: Text(platformPath.name),
                        subtitle: platformPath.path == null
                            ? null
                            : Text(platformPath.path!),
                        // FIXME: [bug] 系统目录这一行可能先于“插入 sources 表
                        //   ”渲染，此时 data[path] 为 null →
                        //   CheckboxListTile(value: null) 且非 tristate，
                        //   debug 下会触发断言。`?? false`。
                        value: data[platformPath.path],
                        onChanged: (value) => sourceRepo.update(
                          platformPath.path!,
                          value ?? false,
                        ),
                      ),
                    ],
                  ),
                ListTile(
                  minTileHeight: 0,
                  minVerticalPadding: 0,
                  title: Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 4),
                    child: Text(
                      '自定义文件夹',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface
                            .withAlpha(180),
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                // TODO: Android 端权限由系统管理，需要能处理权限丢失的情况
                ListTile(
                  leading: const Icon(Icons.add),
                  title: const Text('添加文件夹'),
                  onTap: () async {
                    var uri = await fileUtils.getDirectory();
                    if (uri == null) {
                      if (context.mounted) {
                        showSnackBar(context, Icons.warning, '未选择任何文件夹');
                      }
                      return;
                    }
                    sourceRepo.insert(uri, true);
                  },
                ),
                ...data.entries
                    // 除去系统路径
                    .where((i) => i.key != platformPath.path)
                    .map(
                      (item) => Dismissible(
                        key: Key(item.key),
                        background: Container(
                          color: Theme.of(context).colorScheme.errorContainer,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 16),
                              child: Icon(
                                Icons.delete_forever,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onErrorContainer,
                              ),
                            ),
                          ),
                        ),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) => sourceRepo.delete(item.key),
                        child: CheckboxListTile(
                          secondary: const Icon(Icons.folder),
                          title: Text(
                            p.basename(
                              scannerUtils.getSourceKeyFromUri(item.key),
                            ),
                          ),
                          subtitle: Text(
                            scannerUtils.getSourceKeyFromUri(item.key),
                          ),
                          value: item.value,
                          onChanged: (value) =>
                              sourceRepo.update(item.key, value ?? false),
                        ),
                      ),
                    ),
              ],
            ),
            error: (e, _) => Text(e.toString()),
            loading: () => const Center(child: CircularProgressIndicator()),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final uris = await ref.read(sourcesProvider.future);
          if (context.mounted) {
            await showScanningDialog(
              context,
              uris.keys.where((element) => uris[element] ?? false).toSet(),
            );
          }
        },
        isExtended: true,
        icon: const Icon(Icons.refresh),
        label: const Text('刷新曲库'),
      ),
    );
  }
}
