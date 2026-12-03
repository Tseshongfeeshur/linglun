import 'package:linglun/core/text/collation_of.dart';
import 'package:linglun/core/tracks_repo/track_info.dart';

final _whitespacePattern = RegExp(r'\s+');
final _includeChinese = RegExp(r'\p{Script=Han}', unicode: true);

List<TrackInfo> searchTracks(List<TrackInfo> list, String keyword) {
  final keywords = keyword
      .split(_whitespacePattern)
      .where((i) => i.isNotEmpty)
      .map((e) => e.toLowerCase())
      .map(
        (e) => _includeChinese.hasMatch(e)
            ? [e]
            // 非中文就也匹配其去音标形式
            : [e, collationOf(e).sort.replaceAll(_whitespacePattern, '')],
      )
      .toList();

  final result = list
      .where(
        // 要求所有词都命中
        (i) => keywords.every(
          // 每个词的原文形式或去音标形式任一命中
          (word) => word.any((pattern) => i.searchKey.contains(pattern)),
        ),
      )
      .toList();
  return result;
}
