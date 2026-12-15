import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/processor/search/keyword_notifier.dart';

final artistsKeywordProvider = NotifierProvider<KeywordNotifier, String>(
  KeywordNotifier.new,
);
