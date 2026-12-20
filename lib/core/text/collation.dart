import 'package:linglun/core/text/collation_of.dart';

/// 一个名字（标题 / 歌手 / 专辑）的分组键与组内排序键。
/// 扫描时一次算好，规则见 core/text/collation_of.dart。
class Collation {
  final String group; // 分组键，如 'A'、'か'、'ㄱ'、'#'
  final String sort; // 组内排序键
  final int rank;

  new({required this.group, required this.sort}) : rank = groupRank(group);

  new _withRank({required this.group, required this.sort, required this.rank});

  Collation copyWith({String? group, String? sort}) {
    final nextGroup = group ?? this.group;
    return Collation._withRank(
      group: nextGroup,
      sort: sort ?? this.sort,
      // 根据 group 的差异情况重新计算 rank
      rank: nextGroup != this.group ? groupRank(nextGroup) : rank,
    );
  }

  /// 先比分组，再比组内排序键
  int compareTo(Collation other) {
    final r = rank.compareTo(other.rank);
    // String.compareTo 按 UTF-16 码元逐个比较，与语言环境无关；
    // 大小写和音标已在 collationOf 里统一，所以这里不需要再处理。
    return r != 0 ? r : sort.compareTo(other.sort);
  }
}
