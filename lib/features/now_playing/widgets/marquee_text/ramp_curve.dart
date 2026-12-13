import 'package:material_ui/material_ui.dart';

class RampCurve extends Curve {
  /// 缓动时长占总时长的比例（Curve 拿不到总时长，只能绕一下）
  final double a;
  const new(this.a); // 要求 0 < a <= 0.5

  @override
  // v-t 图像的 S 关于 t 的函数
  double transformInternal(double t) {
    // 匀速段的速度（即目标速度，v-t 图像梯形的高）
    // 速度 = 总路程 1 / 等效匀速时长 (1 - a)，保证终点正好是 1
    // 总时长比匀速总时长多了一个变速段时长：
    // 变速段平均速度是目标速度减半，因此时长加倍
    // 因此匀速总时长为 1 - a
    final v = 1 / (1 - a);
    // 加速段位移
    // 即求梯形左部的直角三角形面积
    if (t < a) {
      // v-t 图像加速段（梯形左腰）的斜率
      final k = v / a;
      // 目标三角形（要求面积的三角形）的高
      final h = k * t;
      // 面积
      return t * h / 2;
    }
    // 减速段位移
    // 即求梯形面积（即总路程，1） - 右部的直角三角形面积
    if (t > 1 - a) {
      // v-t 图像减速段（梯形右腰）的斜率
      final k = -(v / a);
      // 目标三角形的高
      final h = k * (t - 1);
      // 目标三角形面积
      final s = (1 - t) * h / 2;
      // 目标面积
      // 总路程恒为 1，减去还没走完的小三角形
      return 1 - s;
    }
    // 匀速段位移
    // 即求一个完整三角形面积 + 矩形面积
    return a * v / 2 + (t - a) * v;
  }
}
