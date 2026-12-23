import 'package:flutter_taglib/flutter_taglib.dart';
import 'package:linglun/features/sources/scanner/simple_tag.dart';
import 'package:linglun/features/sources/scanner/utils/artist_splitter.dart';

/// 读取指定标签的首个值，忽略键名大小写及值首尾的空白。
String? _readProperty(Map<String, List<String>> properties, String key) {
  for (final entry in properties.entries) {
    if (entry.key.toUpperCase() == key && entry.value.isNotEmpty) {
      final value = entry.value.first.trim();
      if (value.isNotEmpty) {
        return value;
      }
    }
  }
  return null;
}

/// 解析编号，兼容 "2" 和 "2/3" 两种格式。
/// 缺失、无法解析或非正数的编号均视为 null。
int? _parseNumber(String? value) {
  final number = int.tryParse(value?.split('/').first.trim() ?? '');
  return number != null && number > 0 ? number : null;
}

Future<SimpleTag> readSimpleTag(String uri) async {
  final file = await TagLibFile.openAsync(uri);
  if (file == null) {
    throw Exception('failed to open file');
  }

  try {
    final properties = file.properties;
    final trackNumber = file.track;

    return SimpleTag(
      title: file.title.isEmpty ? null : file.title,
      artists: splitArtists(file.artist),
      album: file.album.isEmpty ? null : file.album,
      // 仅在存在专辑名称时保留专辑艺术家。
      albumArtist: file.album.isEmpty
          ? null
          : _readProperty(properties, 'ALBUMARTIST'),
      discNumber: _parseNumber(_readProperty(properties, 'DISCNUMBER')),
      trackNumber: trackNumber > 0 ? trackNumber : null,
      duration: file.duration,
    );
  } finally {
    file.close();
  }
}
