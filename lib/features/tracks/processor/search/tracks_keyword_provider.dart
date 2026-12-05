import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/processor/keyword_notifier.dart';

final tracksKeywordProvider = NotifierProvider<KeywordNotifier, String>(
  KeywordNotifier.new,
);
