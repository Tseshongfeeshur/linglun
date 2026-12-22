import 'package:material_ui/material_ui.dart';

Future<T?> showLoadingHinterDialog<T>(
  BuildContext context,
  Future<T> Function() task,
) async {
  return await showDialog<T>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: false,
    builder: (context) => _LoadingHinter<T>(task: task),
  );
}

class _LoadingHinter<T> extends StatefulWidget {
  final Future<T> Function() task;

  const new({required this.task});

  @override
  State<_LoadingHinter<T>> createState() => _LoadingHinterState<T>();
}

class _LoadingHinterState<T> extends State<_LoadingHinter<T>> {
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
    finishTask();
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
