/// 一个名字（标题 / 歌手 / 专辑）的分组键与组内排序键。
/// 扫描时一次算好，规则见 data/utils/collation_of.dart。
class Collation {
  final String group; // 分组键，如 'A'、'か'、'ㄱ'、'#'
  final String sort; // 组内排序键

  const new({required this.group, required this.sort});

  Collation copyWith({String? group, String? sort}) {
    return Collation(group: group ?? this.group, sort: sort ?? this.sort);
  }
}
