import 'package:material_ui/material_ui.dart';

class FadeMask extends StatelessWidget {
  /// 渐变进度
  final double progress;

  /// 目标渐变宽度
  final double fadeWidth;

  /// 滚动结束时末端渐变是否保留
  final bool keepFadeOnEnd;

  final Widget child;

  const new({
    super.key,
    this.progress = 1,
    this.fadeWidth = 0,
    this.keepFadeOnEnd = true,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) {
        return LinearGradient(
          colors: [
            Colors.transparent,
            Colors.white,
            Colors.white,
            Colors.transparent,
          ],
          stops: [
            0,
            (progress * fadeWidth / bounds.width).clamp(0, 0.5),
            keepFadeOnEnd
                ? 1 - (fadeWidth / bounds.width).clamp(0, 0.5)
                : 1 - (progress * fadeWidth / bounds.width).clamp(0, 0.5),
            1,
          ],
        ).createShader(bounds);
      },
      child: child,
    );
  }
}
