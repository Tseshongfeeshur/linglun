import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/tracks_repo/tracks_provider.dart';
import 'package:linglun/features/library/multicheck/multicheck_provider.dart';
import 'package:material_ui/material_ui.dart';

class MulticheckButton extends ConsumerWidget {
  const new({super.key});

  PopupMenuEntry<void> _buildItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Function() onTap,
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
    final checking = ref.watch(multicheckProvider).checking;

    return checking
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
                label: '全选',
                onTap: () async {
                  final tracks = (await ref.read(tracksProvider.future))
                      .map((i) => i.sourceKey)
                      .toList();
                  ref.read(multicheckProvider.notifier).add(tracks);
                },
              ),
              _buildItem(
                context: context,
                icon: Icons.deselect,
                label: '全不选',
                onTap: () async {
                  final tracks = (await ref.read(tracksProvider.future))
                      .map((i) => i.sourceKey)
                      .toList();
                  ref.read(multicheckProvider.notifier).remove(tracks);
                },
              ),
              _buildItem(
                context: context,
                icon: Icons.flip,
                label: '反选',
                onTap: () async {
                  final exists = ref.read(multicheckProvider).selected;
                  final tracks = (await ref.read(tracksProvider.future))
                      .map((i) => i.sourceKey)
                      .toList();
                  var toAdd = <String>[];
                  var toRemove = <String>[];

                  for (final t in tracks) {
                    if (exists.contains(t)) {
                      // 移除掉曾被选中的
                      toRemove.add(t);
                    } else {
                      // 选中曾未选中的
                      toAdd.add(t);
                    }
                  }

                  ref.read(multicheckProvider.notifier)
                    ..remove(toRemove)
                    ..add(toAdd);
                },
              ),
              _buildItem(
                context: context,
                icon: Icons.done,
                label: '选中曾被移除项',
                onTap: () async {
                  final tracks = (await ref.read(tracksProvider.future))
                      .where((i) => i.removed)
                      .map((i) => i.sourceKey)
                      .toList();
                  ref.read(multicheckProvider.notifier).add(tracks);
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
                // TODO
                onTap: () {},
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
                onTap: () => ref.read(multicheckProvider.notifier).done(),
              ),
            ],
            tooltip: '多选操作',
            icon: const Icon(Icons.more_vert),
            style: IconButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
            ),
          )
        : IconButton(
            onPressed: () => ref.read(multicheckProvider.notifier).start(),
            icon: const Icon(Icons.check_box_outlined),
          );
  }
}
