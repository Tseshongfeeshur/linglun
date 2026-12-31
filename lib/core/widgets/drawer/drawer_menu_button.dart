import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/widgets/drawer/drawer_state.dart';
import 'package:linglun/core/layout/window_layout.dart';
import 'package:linglun/core/widgets/drawer/drawer_provider.dart';
import 'package:linglun/core/widgets/reveal_icon.dart';
import 'package:material_ui/material_ui.dart';

class DrawerMenuButton extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final drawerState = ref.watch<DrawerState>(drawerProvider);
    final layout = context.layout;

    return Center(
      child: IconButton(
        onPressed: () =>
            ref.read(drawerProvider.notifier).switchExtendingAt(layout),
        icon: RevealIcon(
          isFilled: drawerState.isExpandedAt(layout),
          outlineIcon: Icons.menu,
          filledIcon: Icons.menu_open,
          outlineIconColor: Theme.of(context).colorScheme.onSurfaceVariant,
          filledIconColor: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
