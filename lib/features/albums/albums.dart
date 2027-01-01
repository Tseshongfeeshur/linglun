import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/layout/window_layout.dart';
import 'package:linglun/core/widgets/drawer/drawer_menu_button.dart';
import 'package:linglun/core/widgets/empty_view.dart';
import 'package:linglun/core/widgets/list_actions.dart';
import 'package:linglun/features/albums/processor/processed_albums_provider.dart';
import 'package:linglun/features/albums/processor/search/albums_keyword_provider.dart';
import 'package:linglun/features/albums/processor/sort/albums_sort_provider.dart';
import 'package:linglun/features/albums/widgets/albums_list_view.dart';
import 'package:material_ui/material_ui.dart';

class Albums extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keyword = ref.watch(albumsKeywordProvider);
    final albums = ref.watch(processedAlbumsProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        leading: context.layout == WindowLayout.phone
            ? const DrawerMenuButton()
            : null,
        title: const Text('专辑', overflow: TextOverflow.fade),
        actions: [
          ListActions(
            sortProvider: albumsSortProvider,
            keywordProvider: albumsKeywordProvider,
          ),
        ],
      ),
      body: Align(
        alignment: AlignmentGeometry.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: albums.when(
            data: (data) => data.isEmpty
                ? EmptyView(searching: keyword.isNotEmpty)
                : AlbumsListView(processedAlbums: data),
            error: (error, stack) {
              debugPrintStack(stackTrace: stack, label: error.toString());
              return Text(error.toString());
            },
            loading: () => const Center(child: CircularProgressIndicator()),
          ),
        ),
      ),
    );
  }
}
