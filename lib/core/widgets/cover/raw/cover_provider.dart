import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_taglib/flutter_taglib.dart';

final coverProvider = FutureProvider.autoDispose.family<Uint8List?, String>(((
  ref,
  uri,
) async {
  TagLibFile? file;
  Uint8List? result;
  try {
    file = await TagLibFile.openAsync(uri);
    if (file == null || !file.hasCover) return null;

    result = file.coverData;
  } finally {
    file?.close();
  }
  return result;
}));
