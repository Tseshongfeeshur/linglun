import 'dart:async';
import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:linglun/features/now_playing/widgets/marquee_text/fade_mask.dart';
import 'package:linglun/features/now_playing/widgets/marquee_text/ramp_curve.dart';
import 'package:material_ui/material_ui.dart';

class MarqueeText extends StatefulWidget {
  final InlineSpan text;

  /// 两轮文本的间距
  final double gap;

  /// 滚动速度（px/s）
  final double speed;

  /// 缓动时长
  final Duration rampDuration;

  /// 两次滚动间的时间间隔
  final Duration pauseDuration;

  /// 滚动结束时末端渐变遮罩是否保留
  final bool keepTrailingFade;

  /// 渐变遮罩的渐变宽度
  final double maskFadeWidth;

  /// 渐变遮罩渐显时长
  final Duration maskFadeDuration;

  const new({
    super.key,
    required this.text,
    this.gap = 42,
    this.speed = 42,
    this.rampDuration = Duration.zero,
    this.pauseDuration = Duration.zero,
    this.keepTrailingFade = true,
    this.maskFadeWidth = 14,
    this.maskFadeDuration = Duration.zero,
  });

  @override
  State<MarqueeText> createState() => _MarqueeTextState();
}

class _MarqueeTextState extends State<MarqueeText>
    with SingleTickerProviderStateMixin {
  /// 提供随时间变化的线性值
  late final AnimationController _controller;
  Timer? _pauseTimer;

  // 测量文本宽
  double _measure() {
    final painter = TextPainter(
      text: widget.text,
      textDirection: Directionality.of(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  // 安排动画启动
  void _scheduleStart() {
    // 保证最多只有一个 Timer
    _pauseTimer?.cancel();
    _controller.reset();
    _pauseTimer = Timer(
      widget.pauseDuration,
      () => _controller.forward(from: 0),
    );
  }

  // 为宽度计算时长
  Duration _durationFor(double textWidth) => Duration(
    milliseconds:
        // 一轮走的距离是文本宽加间隔
        ((textWidth + widget.gap) / widget.speed * 1000).round() +
        widget.rampDuration.inMilliseconds,
  );

  // 将滚动动画与状态同步
  void _syncAnimation(double textWidth, bool shouldScroll) {
    // 不该滚动 -> 停止
    if (!shouldScroll) {
      _controller
        ..stop()
        ..reset();
      _pauseTimer?.cancel();
      return;
    }

    // 该滚动时
    final duration = _durationFor(textWidth);

    // 时长没变，代表文本宽度、间距、速度均不变，
    if (_controller.duration == duration &&
        // 若此时动画已安排（正滚动 / 正等待），
        (_controller.isAnimating || (_pauseTimer?.isActive ?? false))) {
      // 则不应干预
      return;
    }

    // 否则更新时长并安排启动
    _controller.duration = duration;
    _scheduleStart();
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _controller.addListener(() {
      if (_controller.isCompleted) {
        _scheduleStart();
      }
    });
  }

  @override
  void didUpdateWidget(covariant MarqueeText oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 如果文本变了立刻停止，交给下次 _syncAnimation 重新安排
    if (oldWidget.text.toPlainText() != widget.text.toPlainText()) {
      _controller
        ..stop()
        ..reset();
      _pauseTimer?.cancel();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _pauseTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: LayoutBuilder(
        builder: ((context, constraints) {
          // 容器宽度
          final boxWidth = constraints.maxWidth;
          final textWidth = _measure();
          final shouldScroll = textWidth > boxWidth;

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            // 动画与状态同步
            _syncAnimation(textWidth, shouldScroll);
          });

          // 总时长
          final total = _durationFor(textWidth).inMilliseconds;
          // 缓动时长占总时长的比例
          final a = (widget.rampDuration.inMilliseconds / total).clamp(
            0.001,
            0.5,
          );

          // 需要滚动才画多余组件（动画、位移、遮罩）
          if (shouldScroll) {
            return AnimatedBuilder(
              animation: _controller,
              child:
                  // 滚动时文字不必每帧重新记录绘制指令
                  RepaintBoundary(
                    child: Row(
                      children: [
                        RichText(text: widget.text, maxLines: 1),
                        SizedBox(width: widget.gap),
                        // 对读屏软件排除重复文字
                        ExcludeSemantics(
                          child: RichText(text: widget.text, maxLines: 1),
                        ),
                        SizedBox(width: widget.gap),
                      ],
                    ),
                  ),
              builder: (context, child) {
                // 随时间变化的线性值
                final time = _controller.value;

                // 将线性值用曲线映射为进度
                final scrollProgress = RampCurve(a).transform(time);

                // 通过总时长算遮罩渐变的线性进度
                final double linearProgress;
                if (widget.maskFadeDuration.inMilliseconds == 0) {
                  linearProgress = 1;
                } else {
                  linearProgress =
                      (min(time, 1 - time) *
                              total /
                              widget.maskFadeDuration.inMilliseconds)
                          .clamp(0.0, 1.0);
                }

                // 将线性值用曲线映射为缓动进度
                final fadeProgress = Curves.easeInOutCubic.transform(
                  linearProgress,
                );

                return FadeMask(
                  progress: fadeProgress,
                  fadeWidth: widget.maskFadeWidth,
                  keepFadeOnEnd: widget.keepTrailingFade,
                  child: OverflowBox(
                    alignment: Alignment.centerLeft,
                    maxWidth: double.infinity,
                    fit: OverflowBoxFit.deferToChild,
                    child: Transform.translate(
                      offset: Offset(
                        -(textWidth + widget.gap) * scrollProgress,
                        0,
                      ),
                      child: child,
                    ),
                  ),
                );
              },
            );
          } else {
            // 不需要滚动就直接渲染文本
            return RichText(text: widget.text, maxLines: 1);
          }
        }),
      ),
    );
  }
}
