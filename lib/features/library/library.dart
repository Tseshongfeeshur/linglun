import 'package:linglun/core/layout/window_layout.dart';
import 'package:linglun/features/library/keyword_provider.dart';
import 'package:linglun/features/library/process_tracks/processed_tracks_provider.dart';
import 'package:linglun/features/library/process_tracks/sort_tracks.dart';
import 'package:linglun/features/sources/sources.dart';
import 'package:linglun/core/drawer/drawer_menu_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linglun/features/library/widgets/tracks_actions/tracks_actions.dart';
import 'package:linglun/features/library/widgets/tracks_list_view.dart';

/// 曲库页：自己持有 Scaffold/AppBar，页面状态（排序方式）放在 State 里，
/// 用 setState；曲目数据来自全局的 tracksProvider。
class Library extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<Library> createState() => _TrackLibState();
}

class _TrackLibState extends ConsumerState<Library> {
  // 默认按标题升序。
  // TODO: 使用 provider 而非状态
  SortConfig sortConfig = const SortConfig(TrackSort.title, false);

  @override
  Widget build(BuildContext context) {
    final keyword = ref.watch(keywordProvider);
    final processConfig = ProcessConfig(
      sortConfig: sortConfig,
      keyword: keyword,
    );
    final loader = ref.watch(processedTracksProvider(processConfig));

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        leading: context.layout == WindowLayout.phone
            ? const DrawerMenuButton()
            : null,
        title: const Text('曲库', style: TextStyle(overflow: TextOverflow.fade)),
        actions: [
          TracksActions(
            sortConfig: sortConfig,
            onSortChanged: (value) => setState(() => sortConfig = value),
          ),
        ],
      ),
      // 列表限宽 960 并顶部居中。
      body: Align(
        alignment: AlignmentGeometry.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: loader.when(
            data: (data) => data.isEmpty
                ? EmptyView(searching: keyword.isNotEmpty)
                : TracksListView(groupedTracks: data, sortConfig: sortConfig),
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

class EmptyView extends StatelessWidget {
  final bool? searching;
  const new({super.key, this.searching});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 20,
        children: [
          Icon(
            searching == true ? Icons.search_off : Icons.inbox,
            size: 64,
            color: Theme.of(context).colorScheme.secondaryContainer,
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
