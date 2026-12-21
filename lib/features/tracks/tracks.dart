import 'package:linglun/core/layout/window_layout.dart';
import 'package:linglun/core/widgets/empty_view.dart';
import 'package:linglun/core/widgets/list_actions.dart';
import 'package:linglun/core/widgets/show_confirm_dialog.dart';
import 'package:linglun/features/tracks/processor/search/tracks_keyword_provider.dart';
import 'package:linglun/features/tracks/processor/processed_tracks_provider.dart';
import 'package:linglun/features/tracks/processor/sort/tracks_sort_provider.dart';
import 'package:linglun/features/tracks/selector/select_button.dart';
import 'package:linglun/features/tracks/selector/select_provider.dart';
import 'package:linglun/features/sources/sources.dart';
import 'package:linglun/core/drawer/drawer_menu_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linglun/features/tracks/widgets/tracks_list_view.dart';

/// 曲库页：自己持有 Scaffold/AppBar。
class Tracks extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keyword = ref.watch(tracksKeywordProvider);
    final selectState = ref.watch(selectProvider);
    final tracks = ref.watch(processedTracksProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        leading: context.layout == WindowLayout.phone
            ? const DrawerMenuButton()
            : null,
        title: Text(
          selectState.selecting ? '已选 ${selectState.selected.length} 首' : '曲库',
          overflow: TextOverflow.fade,
        ),
        actions: [
          ListActions(
            otherActions: [const SelectButton()],
            sortProvider: tracksSortProvider,
            keywordProvider: tracksKeywordProvider,
          ),
        ],
      ),
      // 列表限宽 960 并顶部居中。
      body: PopScope(
        canPop: !selectState.selecting,
        onPopInvokedWithResult: (didPop, result) async {
          if (selectState.selected.isNotEmpty) {
            final comfirm = await showConfirmDialog(
              context,
              '退出多选',
              '当前有被选中的项目，确定退出多选模式吗？',
            );
            if (comfirm) ref.read(selectProvider.notifier).exit();
          } else {
            ref.read(selectProvider.notifier).exit();
          }
        },
        child: Align(
          alignment: AlignmentGeometry.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: tracks.when(
              data: (data) => data.isEmpty
                  ? EmptyView(
                      searching: keyword.isNotEmpty,
                      action: FilledButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: ((context) =>
                                // TODO: 使用 Go Router 解决互相依赖
                                const Sources(hideDrawerButton: true)),
                          ),
                        ),
                        child: const Text('扫描歌曲'),
                      ),
                    )
                  : TracksListView(
                      processedTracks: data,
                      isDense: context.layout == WindowLayout.phone,
                    ),
              error: (error, stack) {
                debugPrintStack(stackTrace: stack, label: error.toString());
                return Text(error.toString());
              },
              loading: () => const Center(child: CircularProgressIndicator()),
            ),
          ),
        ),
      ),
    );
  }
}
