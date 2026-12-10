import 'package:linglun/core/layout/window_layout.dart';
import 'package:linglun/core/drawer/drawer_menu_button.dart';
import 'package:linglun/features/albums/processor/processed_albums_provider.dart';
import 'package:linglun/features/albums/processor/search/albums_keyword_provider.dart';
import 'package:linglun/features/albums/widgets/albums_actions.dart';
import 'package:linglun/features/albums/widgets/albums_list_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Albums extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keyword = ref.watch(albumsKeywordProvider);
    final loader = ref.watch(processedAlbumsProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        leading: context.layout == WindowLayout.phone
            ? const DrawerMenuButton()
            : null,
        title: const Text('专辑', overflow: TextOverflow.fade),
        actions: [const AlbumsActions()],
      ),
      body: Align(
        alignment: AlignmentGeometry.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: loader.when(
            data: (data) => data.isEmpty
                ? _EmptyView(searching: keyword.isNotEmpty)
                : AlbumsListView(processedAlbums: data),
            error: (err, _) {
              return Text(err.toString());
            },
            loading: () => const Center(child: CircularProgressIndicator()),
          ),
        ),
      ),
    );
  }
}

// TODO: [dup] 同 artists.dart 的 _EmptyView。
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
            searching == true ? '无结果' : '无专辑',
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 48),
        ],
      ),
    );
  }
}
