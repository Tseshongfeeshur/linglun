import 'package:linglun/core/layout/window_layout.dart';
import 'package:linglun/features/tracks/processor/search/tracks_keyword_provider.dart';
import 'package:linglun/features/tracks/processor/processed_tracks_provider.dart';
import 'package:linglun/features/tracks/selector/select_provider.dart';
import 'package:linglun/features/sources/sources.dart';
import 'package:linglun/core/drawer/drawer_menu_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linglun/features/tracks/widgets/tracks_actions.dart';
import 'package:linglun/features/tracks/widgets/tracks_list_view.dart';

/// 曲库页：自己持有 Scaffold/AppBar，页面状态（排序方式）放在 State 里，
/// 用 setState；曲目数据来自全局的 tracksProvider。
class Tracks extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<Tracks> createState() => _TracksState();
}

// TODO: [clean] 没有任何 State 字段 → ConsumerWidget；上面的类注释“页面状态（
//   排序方式）放在 State 里，用 setState”已过时（现在全在 provider）。
class _TracksState extends ConsumerState<Tracks> {
  @override
  Widget build(BuildContext context) {
    final keyword = ref.watch(tracksKeywordProvider);
    final selectState = ref.watch(selectProvider);
    final loader = ref.watch(processedTracksProvider);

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
        actions: [const TracksActions()],
      ),
      // 列表限宽 960 并顶部居中。
      body: PopScope(
        canPop: !selectState.selecting,
        onPopInvokedWithResult: (didPop, result) {
          if (selectState.selected.isNotEmpty) {
            showDialog(
              context: context,
              // TODO: [dup] 这个确认框与 select_button.dart 里“删除所选条目”
              //   的对话框结构相同 → showConfirmDialog(context, title,
              //   message, confirmLabel)，build 也能缩短一半。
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
                          '退出多选',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(
                          width: 800,
                          child: Text('当前有被选中的项目，确定退出多选模式吗？'),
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
                              onPressed: () {
                                ref.read(selectProvider.notifier).done();
                                Navigator.pop(context);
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
          } else {
            ref.read(selectProvider.notifier).done();
          }
        },
        child: Align(
          alignment: AlignmentGeometry.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: loader.when(
              data: (data) => data.isEmpty
                  ? _EmptyView(searching: keyword.isNotEmpty)
                  : TracksListView(processedTracks: data),
              error: (err, _) {
                return Text(err.toString());
              },
              loading: () => const Center(child: CircularProgressIndicator()),
            ),
          ),
        ),
      ),
    );
  }
}

// TODO: [dup] 同 artists.dart 的 _EmptyView（这里多一个“扫描歌曲”按钮，传
//   action 即可）。
class _EmptyView extends StatelessWidget {
  final bool? searching;
  const new({this.searching});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 20,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).colorScheme.surfaceContainer,
            ),
            child: searching == true
                ? Padding(
                    // 平衡视觉
                    padding: const EdgeInsets.only(left: 4),
                    child: Icon(
                      Icons.search_off,
                      size: 64,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  )
                : Icon(
                    Icons.inbox,
                    size: 64,
                    color: Theme.of(context).colorScheme.outline,
                  ),
          ),
          if (searching != true)
            FilledButton(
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
          if (searching == true)
            const Text('无结果', style: TextStyle(fontSize: 16)),
          const SizedBox(height: 48),
        ],
      ),
    );
  }
}
