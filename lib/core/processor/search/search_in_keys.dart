import 'package:linglun/core/processor/search/search_key_of.dart';
import 'package:linglun/core/text/collation_of.dart';

final _includeChinese = RegExp(r'\p{Script=Han}', unicode: true);

// TODO: [perf] 返回下标再由调用方 `[for (final i in indexes) data[i]]` 取回，
//   调用方还要先 `.map(searchKey).toList()` 建临时 List。改成泛型 `List<T>
//   filterByKeyword<T>(List<T> items, String Function(T) keyOf, String
//   keyword)`；关键词为空时直接返回原列表（现在会建一个 0..n-1 的下标表）。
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
