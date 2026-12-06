final whitespacePattern = RegExp(r'\s+');

class SearchKeyClip {
  final String text;
  final String sort;

  new({required this.text, required this.sort});
}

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
      : text.replaceAll(whitespacePattern, '').toLowerCase();
  final s = sort.isEmpty ? '' : sort.replaceAll(whitespacePattern, '');
  final initials = _initials(sort);

  final out = StringBuffer()
    ..writeln(t)
    ..writeln(s)
    ..writeln(initials);
  return out.toString();
}

/// 多条合并（如 artistTexts + artistSorts）
String searchKeyOf(List<SearchKeyClip> clips) {
  final len = clips.length;
  if (len == 0) return '';

  final out = StringBuffer();
  for (var i = 0; i < len; i++) {
    final clip = clips[i];
    out.write(_buildSearchVariants(clip.text, clip.sort));
  }
  return out.toString();
}
