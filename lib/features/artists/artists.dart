import 'package:linglun/core/layout/window_layout.dart';
import 'package:linglun/core/drawer/drawer_menu_button.dart';
import 'package:linglun/core/widgets/empty_view.dart';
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
    final artists = ref.watch(processedArtistsProvider);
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
          child: artists.when(
            data: (data) => data.isEmpty
                ? EmptyView(searching: keyword.isNotEmpty)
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
