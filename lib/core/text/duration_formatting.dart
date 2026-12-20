String pad2(int n) => n.toString().padLeft(2, '0');

extension DurationFormatting on Duration {
  String toClockString() {
    final totalSeconds = (inMilliseconds ~/ 1000);
    final h = totalSeconds ~/ 60 ~/ 60;
    final m = totalSeconds ~/ 60 % 60;
    final s = totalSeconds % 60;
    return '${h != 0 ? '${pad2(h)}:' : ''}${pad2(m)}:${pad2(s)}';
  }
}
