/// 一个名字（标题 / 歌手 / 专辑）的分组键与组内排序键。
// TODO: [doc] 路径过时，现在是 core/text/collation_of.dart。
/// 扫描时一次算好，规则见 data/utils/collation_of.dart。
// TODO: [perf] compareCollations 每次比较都调两次 groupRank（取 runes.first +
//   scriptOf），n log n 次比较里重复算。把 rank 做成 Collation 的字段，在
//   _loadTracks 里创建时算一次。
class Collation {
  final String group; // 分组键，如 'A'、'か'、'ㄱ'、'#'
  final String sort; // 组内排序键

  const new({required this.group, required this.sort});

  Collation copyWith({String? group, String? sort}) {
    return Collation(group: group ?? this.group, sort: sort ?? this.sort);
  }
}
