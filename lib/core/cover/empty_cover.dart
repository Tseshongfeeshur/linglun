import 'package:material_ui/material_ui.dart';

class EmptyCover extends StatelessWidget {
  final bool removed;
  final bool loading;
  const new({super.key, required this.removed, this.loading = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      // 根据加载情况和移除情况决定显示颜色
      color: loading
          ? Theme.of(context).colorScheme.surfaceContainerHigh
                .withAlpha(removed ? 120 : 255)
          : Theme.of(context).colorScheme.primaryContainer
                .withAlpha(removed ? 120 : 255),
      child: Center(
        child: Icon(
          Icons.music_note,
          // 根据加载情况和移除情况决定显示颜色
          color: loading
              ? Theme.of(context).colorScheme.onSurface
                    .withAlpha(removed ? 60 : 120)
              : Theme.of(context).colorScheme.onPrimaryContainer
                    .withAlpha(removed ? 120 : 255),
        ),
      ),
    );
  }
}
