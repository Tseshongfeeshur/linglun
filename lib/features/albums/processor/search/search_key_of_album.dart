final _whitespacePattern = RegExp(r'\s+');

/// 取各词首字符
String _initials(String sort) {
  if (sort.isEmpty) return '';
  final buf = StringBuffer();
  for (final word in sort.split(' ')) {
    if (word.isNotEmpty) {
      buf.writeCharCode(word.runes.first);
    }
  }
  return buf.toString();
}

/// 单条，原文小写去空白 + sort 去空白 + sort 首字母
String _buildSearchVariants(String text, String sort) {
  final t = text.isEmpty
      ? ''
      : text.replaceAll(_whitespacePattern, '').toLowerCase();
  final s = sort.isEmpty ? '' : sort.replaceAll(_whitespacePattern, '');
  final initials = _initials(sort);

  final out = StringBuffer()
    ..writeln(t)
    ..writeln(s)
    ..writeln(initials);
  return out.toString();
}

String searchKeyOfAlbum({
  required String titleText,
  required String titleSort,
  required String artistTexts,
  required String artistSorts,
}) {
  final title = _buildSearchVariants(titleText, titleSort);
  final artist = _buildSearchVariants(artistTexts, artistSorts);

  return '$title$artist';
}
