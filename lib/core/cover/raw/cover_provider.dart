import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_taglib/flutter_taglib.dart';
import 'package:linglun/core/tracks_repo/track_info.dart';

final coverProvider = FutureProvider.autoDispose.family<Uint8List?, TrackInfo>(
  ((ref, track) async {
    TagLibFile? file;
    Uint8List? result;
    try {
      file = await TagLibFile.openAsync(track.uri);
      if (file == null || !file.hasCover) return null;

      result = file.coverData;
    } finally {
      file?.close();
    }
    return result;
  }),
);
