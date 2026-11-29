import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/features/library/multicheck/multicheck_provider.dart';
import 'package:material_ui/material_ui.dart';

class MulticheckButton extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final checking = ref.watch(multicheckProvider).checking;

    return IconButton(
      onPressed: () => ref.read(multicheckProvider.notifier).toggle(),
      icon: const Icon(Icons.check_box_outlined),
      style: IconButton.styleFrom(
        backgroundColor: checking
            ? Theme.of(context).colorScheme.secondaryContainer
            : Colors.transparent,
      ),
    );
  }
}
