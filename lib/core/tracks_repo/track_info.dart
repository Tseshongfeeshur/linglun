import 'package:linglun/core/text/collation.dart';

// TODO: [design] 注释说不可变，但 List 字段可变；且没有 ==/hashCode，却被当作
//   Riverpod family 的 key（见 cover_provider.dart）。不要把它当 key，用
//   uri/sourceKey。
/// 曲库里的一首歌（不可变）。扫描器产出，Riverpod 里整体替换。
class TrackInfo {
  /// 曲目的"身份"，用来在多次扫描之间认出同一个文件：
  /// Linux 为绝对路径；Android 为 SAF 的 document id（与通过哪个目录授权无关）。
  /// 注意它和 uri 不是一回事——uri 可能因授权方式不同而变化。
  final String sourceKey;

  final String title;
  final Collation titleCollation;

  // artists 不可空，无艺术家时为空列表。
  // TODO: [design] 注释写 artistCollation（单数），字段是 artistCollations。
  //   无艺术家时 _loadTracks 塞了一个占位元素 → artists.length !=
  //   artistCollations.length，两个列表按下标对不上。排序用的“首位艺术家”应单
  //   独成字段 primaryArtistCollation，让 artistCollations 与 artists 等长，
  //   `.first` 的隐含约定也就不需要了。
  // artistCollation 必须非空列表，因为排序依靠 first。
  final List<String> artists;
  final List<Collation> artistCollations;
  // 便于组装艺术家列表
  final List<int> artistIds;

  final String? album;
  final Collation albumCollation;
  final String? albumArtist;
  final Collation albumArtistCollation;
  // 便于组装专辑列表
  final String? albumKey;

  /// 读取/播放用的地址：Linux 是文件路径，Android 是 content:// URI。
  final String uri;
  final String fileName;
  // 搜索用的索引
  final String searchKey;

  // 字节数。平台取不到时可能是 -1（扫描器的"是否未变"判断依赖这个约定）。
  final int sizeBytes;
  final int durationMs;
  final DateTime editTime;
  // 是否已把播放增益写回文件标签（库里只存这个标志，不存增益值）。
  final bool trackGainUpdated;

  // 完整播放结束才 +1；文件变化重新解析时沿用旧值。
  final int playCount;
  // 首次扫描入库的时间；重新解析时沿用旧值。
  final DateTime addTime;
  // 库里有、但磁盘上这次没找到：保留记录（以免丢掉 playCount 等数据）并标记。
  final bool removed;

  const new({
    required this.sourceKey,
    required this.title,
    required this.titleCollation,
    required this.artists,
    required this.artistCollations,
    required this.artistIds,
    this.album,
    required this.albumCollation,
    this.albumArtist,
    required this.albumArtistCollation,
    this.albumKey,
    required this.uri,
    required this.fileName,
    required this.searchKey,
    required this.sizeBytes,
    required this.durationMs,
    required this.editTime,
    required this.trackGainUpdated,
    required this.playCount,
    required this.addTime,
    required this.removed,
  });
}
