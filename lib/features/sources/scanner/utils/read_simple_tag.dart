import 'package:flutter_taglib/flutter_taglib.dart';
import 'package:linglun/features/sources/scanner/simple_tag.dart';
import 'package:linglun/features/sources/scanner/utils/artist_splitter.dart';

String? _readAlbumArtist(TagLibFile file) {
  for (final entry in file.properties.entries) {
    if (entry.key.toUpperCase() == 'ALBUMARTIST' && entry.value.isNotEmpty) {
      final first = entry.value.first.trim();
      if (first.isNotEmpty) {
        return first;
      }
    }
  }
  return null;
}

Future<SimpleTag> readSimpleTag(String uri) async {
  final file = await TagLibFile.openAsync(uri);
  if (file == null) {
    throw Exception('failed to open file');
  }

  SimpleTag? tag;
  try {
    final artists = splitArtists(file.artist);
    tag = SimpleTag(
      title: file.title.isEmpty ? null : file.title,
      artists: artists,
      album: file.album.isEmpty ? null : file.album,
      // 如果专辑字段空，直接丢弃专辑艺术家；
      // 否则使用文件内专辑艺术家标签，若无则空。
      albumArtist: file.album.isEmpty ? null : (_readAlbumArtist(file)),
      duration: file.duration,
    );
  } finally {
    file.close();
  }

  return tag;
}
