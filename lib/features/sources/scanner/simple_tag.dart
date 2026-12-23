/// 从音频文件标签里读出的原始信息（解析阶段的中间产物），
/// 之后由 TrackScanner 补全分组键等字段，变成 TrackInfo。
/// title / artists / album 缺失时为 null（不是空串）。
class SimpleTag {
  final String? title;
  final List<String> artists;
  final String? album;
  final String? albumArtist;

  /// 碟片号
  final int? discNumber;

  /// 音轨号
  final int? trackNumber;

  // 音频文件的时长。部分格式或损坏文件可能无法准确获取。
  final Duration duration;

  new({
    this.title,
    required this.artists,
    this.album,
    this.albumArtist,
    this.discNumber,
    this.trackNumber,
    required this.duration,
  });
}
