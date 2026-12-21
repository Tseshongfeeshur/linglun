import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/tracks_repo/tracks_provider.dart';
import 'package:linglun/core/widgets/show_confirm_dialog.dart';
import 'package:linglun/core/widgets/show_loading_hinter_dialog.dart';
import 'package:linglun/core/widgets/show_snack_bar.dart';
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
    bool warning = false,
  }) {
    return PopupMenuItem<void>(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: warning ? Theme.of(context).colorScheme.error : null,
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              color: warning ? Theme.of(context).colorScheme.error : null,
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
                label: '全选可见项',
                onTap: () => ref.read(selectProvider.notifier).selectAll(),
              ),
              _buildItem(
                context: context,
                icon: Icons.deselect,
                label: '全不选可见项',
                onTap: () => ref.read(selectProvider.notifier).removeAll(),
              ),
              _buildItem(
                context: context,
                icon: Icons.flip,
                label: '反选可见项',
                onTap: () =>
                    ref.read(selectProvider.notifier).invertSelection(),
              ),
              _buildItem(
                context: context,
                icon: Icons.done,
                label: '选中可见的曾被移除项',
                onTap: () {
                  final tracks = ref.read(processedTracksProvider);
                  tracks.whenData((data) {
                    final toSelect = data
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
                  final confirm = await showConfirmDialog(
                    context,
                    '删除所选条目',
                    '该操作会删除所选曲目的数据，包括歌曲信息、播放次数等，但不会删除曲目文件。下次扫描时，若该曲目仍位于选中的歌曲来源内，则将重新出现。一定要删除吗？',
                  );

                  if (confirm) {
                    final selected = ref.read(selectProvider).selected;
                    final repo = ref.read(tracksRepoProvider);
                    try {
                      if (context.mounted) {
                        showLoadingHinterDialog(context);
                      }
                      await repo.delete(selected.toList());
                    } catch (error, stack) {
                      debugPrintStack(
                        stackTrace: stack,
                        label: error.toString(),
                      );
                      if (context.mounted) {
                        Navigator.pop(context);
                        showSnackBar(context, Icons.error, error.toString());
                      }
                    } finally {
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                      // 若成功则退出多选
                      ref.read(selectProvider.notifier).exit();
                    }
                  }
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
                onTap: () => ref.read(selectProvider.notifier).exit(),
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
