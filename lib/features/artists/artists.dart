import 'package:linglun/core/layout/window_layout.dart';
import 'package:linglun/core/drawer/drawer_menu_button.dart';
import 'package:linglun/features/artists/processor/processed_artists_provider.dart';
import 'package:linglun/features/artists/processor/search/artists_keyword_provider.dart';
import 'package:linglun/features/artists/widgets/artists_actions.dart';
import 'package:linglun/features/artists/widgets/artists_list_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Artists extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO: [naming] loader 其实是 AsyncValue，不是加载器；叫 artists /
    //   asyncArtists 更准。三个页面都这样叫。
    final loader = ref.watch(processedArtistsProvider);
    final keyword = ref.watch(artistsKeywordProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        leading: context.layout == WindowLayout.phone
            ? const DrawerMenuButton()
            : null,
        title: const Text('艺术家', overflow: TextOverflow.fade),
        actions: [const ArtistsActions()],
      ),
      body: Align(
        alignment: AlignmentGeometry.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: loader.when(
            data: (data) => data.isEmpty
                ? _EmptyView(searching: keyword.isNotEmpty)
                : ArtistsListView(processedArtists: data),
            // TODO: [clean] 只有艺术家页打印 debugPrintStack，albums/tracks
            //   的 error 分支只有 Text(err)，且都没居中。统一成一个
            //   AsyncErrorView。
            error: (err, stack) {
              debugPrintStack(stackTrace: stack);
              return Text(err.toString());
            },
            loading: () => const Center(child: CircularProgressIndicator()),
          ),
        ),
      ),
    );
  }
}

// TODO: [dup] _EmptyView 在 tracks/albums/artists 三处几乎相同（仅文案和按钮
//   不同）→ core/widgets/empty_view.dart，参数 icon/text/action；`bool?
//   searching` + `== true` 改成 `bool searching = false`。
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
          Text(
            searching == true ? '无结果' : '无艺术家',
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 48),
        ],
      ),
    );
  }
}
