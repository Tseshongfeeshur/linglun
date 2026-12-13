import 'package:linglun/core/processor/search/search_key_of.dart';
import 'package:linglun/core/text/collation_of.dart';

final _includeChinese = RegExp(r'\p{Script=Han}', unicode: true);

List<T> filterByKeyword<T>(
  List<T> items,
  String Function(T) keyOf,
  String keyword,
) {
  // 关键词为空时直接返回原列表
  if (keyword.replaceAll(whitespacePattern, '').isEmpty) return items;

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

  final result = <T>[];
  for (final item in items) {
    // 令每个关键字的任意形式匹配
    if (keywords.every(
      (word) => word.any((pattern) => keyOf(item).contains(pattern)),
    )) {
      result.add(item);
    }
  }

  return result;
}
