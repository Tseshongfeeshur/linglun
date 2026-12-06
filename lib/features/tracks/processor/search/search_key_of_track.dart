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

/// 多条合并（如 artistTexts + artistSorts）
String _buildListSearchVariants(List<String> texts, List<String> sorts) {
  final len = texts.length < sorts.length ? texts.length : sorts.length;
  if (len == 0) return '';

  final out = StringBuffer();
  for (var i = 0; i < len; i++) {
    out.write(_buildSearchVariants(texts[i], sorts[i]));
  }
  return out.toString();
}

String searchKeyOfTrack({
  required String titleText,
  required String titleSort,
  required List<String> artistTexts,
  required List<String> artistSorts,
  required String? albumText,
  required String? albumSort,
}) {
  final title = _buildSearchVariants(titleText, titleSort);
  final artists = _buildListSearchVariants(artistTexts, artistSorts);
  final album = (albumText == null || albumSort == null)
      ? ''
      : _buildSearchVariants(albumText, albumSort);

  return '$title$artists$album';
}
