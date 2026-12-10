import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/tracks_repo/tracks_provider.dart';
import 'package:linglun/features/tracks/processor/group/group_tracks.dart';
import 'package:linglun/features/tracks/processor/processed_tracks_provider.dart';
import 'package:linglun/features/tracks/selector/select_provider.dart';
import 'package:material_ui/material_ui.dart';

class SelectButton extends ConsumerWidget {
  const new({super.key});

  PopupMenuEntry<void> _buildItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Function() onTap,
    // TODO: [clean] bool? + `== true` → `bool warning = false`。
    bool? warning,
  }) {
    return PopupMenuItem<void>(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: (warning == true)
                ? Theme.of(context).colorScheme.error
                : null,
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              color: (warning == true)
                  ? Theme.of(context).colorScheme.error
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selecting = ref.watch(selectProvider).selecting;

    return selecting
        ? PopupMenuButton<void>(
            popUpAnimationStyle: AnimationStyle(
              curve: Curves.easeInOutCubic,
              reverseCurve: Curves.easeInOutCubic,
              reverseDuration: 140.ms,
            ),
            itemBuilder: (context) => [
              _buildItem(
                context: context,
                icon: Icons.select_all,
                // TODO: [clean] 下面四个 onTap: () async => ... 没有 await，
                //   async 多余。
                label: '全选可见项',
                onTap: () async =>
                    ref.read(selectProvider.notifier).selectAll(),
              ),
              _buildItem(
                context: context,
                icon: Icons.deselect,
                label: '全不选可见项',
                onTap: () async =>
                    ref.read(selectProvider.notifier).removeAll(),
              ),
              _buildItem(
                context: context,
                icon: Icons.flip,
                label: '反选可见项',
                onTap: () async =>
                    ref.read(selectProvider.notifier).invertSelection(),
              ),
              _buildItem(
                context: context,
                icon: Icons.done,
                label: '选中可见的曾被移除项',
                onTap: () async {
                  final loader = ref.read(processedTracksProvider);
                  loader.whenData((tracks) {
                    final toSelect = tracks
                        .whereType<TrackListItem>()
                        .where((i) => i.track.removed)
                        .map((i) => i.track.sourceKey)
                        .toList();
                    ref.read(selectProvider.notifier).select(toSelect);
                  });
                },
              ),
              const PopupMenuDivider(),
              _buildItem(
                context: context,
                icon: Icons.playlist_add,
                label: '加入歌单',
                // TODO
                onTap: () {},
              ),
              _buildItem(
                context: context,
                icon: Icons.remove_circle,
                label: '删除条目',
                onTap: () async {
                  showDialog(
                    context: context,
                    builder: (context) => Dialog(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 360),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 12,
                            children: [
                              Text(
                                '删除所选条目',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(
                                width: 800,
                                child: Text(
                                  '该操作会删除所选曲目的数据，包括歌曲信息、播放次数等，但不会删除曲目文件。下次扫描时，若该曲目仍位于选中的歌曲来源内，则将重新出现。一定要删除吗？',
                                ),
                              ),
                              Row(
                                spacing: 12,
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  OutlinedButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('再想想'),
                                  ),
                                  FilledButton(
                                    onPressed: () async {
                                      // FIXME: [bug] 先 done() 清空选择、再
                                      //   await 删除：删除抛异常时选择已丢；
                                      //   对话框一直停着，没有进度也没有错误
                                      //   提示（无 try/catch）。顺序应为：读
                                      //   selected → await 删除 → 成功后再退
                                      //   出多选。
                                      final repo = ref.read(tracksRepoProvider);
                                      final selected = ref
                                          .read(selectProvider.notifier)
                                          .done();
                                      await repo.delete(selected.toList());
                                      if (context.mounted) {
                                        Navigator.pop(context);
                                      }
                                    },
                                    child: const Text('确定'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              _buildItem(
                context: context,
                icon: Icons.delete_forever,
                label: '删除文件',
                // TODO
                onTap: () {},
                warning: true,
              ),
              const PopupMenuDivider(),
              _buildItem(
                context: context,
                icon: Icons.exit_to_app,
                label: '退出多选',
                onTap: () => ref.read(selectProvider.notifier).done(),
              ),
            ],
            tooltip: '多选操作',
            icon: const Icon(Icons.more_vert),
            style: IconButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
            ),
          )
        : IconButton(
            onPressed: () => ref.read(selectProvider.notifier).start(),
            icon: const Icon(Icons.check_box_outlined),
          );
  }
}
