import 'package:linglun/core/processor/search/search_key_of.dart';
import 'package:linglun/core/text/collation_of.dart';

final _includeChinese = RegExp(r'\p{Script=Han}', unicode: true);

List<int> searchInKeys(List<String> searchKeys, String keyword) {
  final keywords = keyword
      .split(whitespacePattern)
      .where((i) => i.isNotEmpty)
      .map((e) => e.toLowerCase())
      .map(
        (e) => _includeChinese.hasMatch(e)
            ? [e]
            // 非中文就也匹配其去音标形式
            : [e, collationOf(e).sort.replaceAll(whitespacePattern, '')],
      )
      .toList();

  // final result = searchKeys
  //     .where(
  //       // 要求所有词都命中
  //       (i) => keywords.every(
  //         // 每个词的原文形式或去音标形式任一命中
  //         (word) => word.any((pattern) => pattern.contains(pattern)),
  //       ),
  //     )
  //     .toList();

  final result = <int>[];
  for (var i = 0; i < searchKeys.length; i++) {
    if (keywords.every(
      (word) => word.any((pattern) => searchKeys[i].contains(pattern)),
    )) {
      result.add(i);
    }
  }

  return result;
}
