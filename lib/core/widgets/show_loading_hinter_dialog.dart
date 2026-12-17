import 'package:material_ui/material_ui.dart';

Future<void> showLoadingHinterDialog(BuildContext context) async {
  return await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return PopScope(
        canPop: false,
        child: Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              shape: BoxShape.circle,
            ),
            child: const Center(child: CircularProgressIndicator()),
          ),
        ),
      );
    },
  );
}
