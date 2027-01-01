import 'dart:async';

import 'package:material_ui/material_ui.dart';

Future<T?> showLoadingDialog<T>(
  BuildContext context,
  Future<T> Function() task,
) async {
  return await showDialog<T>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: false,
    builder: (context) => _LoadingDialog<T>(task: task),
  );
}

class _LoadingDialog<T> extends StatefulWidget {
  final Future<T> Function() task;

  const new({required this.task});

  @override
  State<_LoadingDialog<T>> createState() => _LoadingDialogState<T>();
}

class _LoadingDialogState<T> extends State<_LoadingDialog<T>> {
  Future<void> finishTask() async {
    try {
      final result = await widget.task();
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop(result);
    } catch (error, stack) {
      if (!mounted) return;
      debugPrintStack(stackTrace: stack, label: error.toString());
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  @override
  void initState() {
    super.initState();
    unawaited(finishTask());
  }

  @override
  Widget build(BuildContext context) {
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
  }
}
