import 'package:material_ui/material_ui.dart';

class EmptyCover extends StatelessWidget {
  final bool loading;
  const new({super.key, this.loading = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      // 根据加载情况决定显示颜色
      color: loading
          ? Theme.of(context).colorScheme.surfaceContainerHigh
          : Theme.of(context).colorScheme.primaryContainer,
      child: Center(
        child: Icon(
          Icons.music_note,
          // 根据加载情况决定显示颜色
          color: loading
              ? Theme.of(context).colorScheme.onSurface
              : Theme.of(context).colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }
}
