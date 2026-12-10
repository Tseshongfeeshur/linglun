import 'package:material_ui/material_ui.dart';

class EmptyCover extends StatelessWidget {
  // TODO: [clean] bool? + `== true` 的三态没有意义 → `final bool removed;` 默
  //   认 false（loading 同）。
  final bool? removed;
  final bool? loading;
  const new({super.key, this.removed, this.loading});

  @override
  Widget build(BuildContext context) {
    return Container(
      // 根据加载情况和移除情况决定显示颜色
      color: loading == true
          ? Theme.of(context).colorScheme.surfaceContainerHigh
                .withAlpha(removed == true ? 120 : 255)
          : Theme.of(context).colorScheme.primaryContainer
                .withAlpha(removed == true ? 120 : 255),
      child: Center(
        child: Icon(
          Icons.music_note,
          // 根据加载情况和移除情况决定显示颜色
          color: loading == true
              ? Theme.of(context).colorScheme.onSurface
                    .withAlpha(removed == true ? 60 : 120)
              : Theme.of(context).colorScheme.onPrimaryContainer
                    .withAlpha(removed == true ? 120 : 255),
        ),
      ),
    );
  }
}
