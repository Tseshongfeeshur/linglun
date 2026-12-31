/// 曲目的易变状态
class TrackStats {
  final String sourceKey;

  // 是否已把播放增益写回文件标签（库里只存这个标志，不存增益值）。
  final bool trackGainUpdated;

  // 完整播放结束才 +1；文件变化重新解析时沿用旧值。
  final int playCount;

  new({
    required this.sourceKey,
    required this.trackGainUpdated,
    required this.playCount,
  });
}
