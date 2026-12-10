import 'dart:io';

sealed class ThumbnailResult {}

class ThumbnailFound extends ThumbnailResult {
  final File file;
  new(this.file);
}

class ThumbnailNone extends ThumbnailResult {}

class ThumbnailFailed extends ThumbnailResult {}
