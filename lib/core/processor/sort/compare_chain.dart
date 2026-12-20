int compareChain<T>(
  T a,
  T b,
  List<Comparator<T>> comparators,
  bool descending,
) {
  // 无比较键直接相等
  if (comparators.isEmpty) return 0;

  // 先排主要键
  final primary = comparators.first(a, b);
  if (primary != 0) {
    return descending ? -primary : primary;
  }

  // 再排次要键
  for (var i = 1; i < comparators.length; i++) {
    final result = comparators[i](a, b);
    if (result != 0) return result;
  }

  // 此时所有键相等
  return 0;
}
