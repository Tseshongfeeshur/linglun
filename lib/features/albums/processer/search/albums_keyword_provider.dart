import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/processer/keyword_notifier.dart';

final albumsKeywordProvider = NotifierProvider<KeywordNotifier, String>(
  KeywordNotifier.new,
);
