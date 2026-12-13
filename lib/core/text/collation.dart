import 'package:linglun/core/text/collation_of.dart';

/// 一个名字（标题 / 歌手 / 专辑）的分组键与组内排序键。
/// 扫描时一次算好，规则见 core/text/collation_of.dart。
class Collation {
  final String group; // 分组键，如 'A'、'か'、'ㄱ'、'#'
  final String sort; // 组内排序键
  final int rank;

  new({required this.group, required this.sort}) : rank = groupRank(group);

  new _withRank({required this.group, required this.sort, required this.rank});

  Collation copyWith({String? group, String? sort, int? rank}) {
    final nextGroup = group ?? this.group;
    return Collation._withRank(
      group: nextGroup,
      sort: sort ?? this.sort,
      rank: rank ?? (group != null ? groupRank(nextGroup) : this.rank),
    );
  }
}
