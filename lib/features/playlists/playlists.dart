import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/layout/window_layout.dart';
import 'package:linglun/core/widgets/drawer/drawer_menu_button.dart';
import 'package:material_ui/material_ui.dart';

class Playlists extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        leading: context.layout == WindowLayout.phone
            ? const DrawerMenuButton()
            : null,
        title: const Text('歌单'),
      ),
      body: const Center(child: Text('Playlist')),
    );
  }
}
