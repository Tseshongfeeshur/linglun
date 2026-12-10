import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/processor/search/keyword_notifier.dart';

// TODO: [clean] 缺泛型参数，albums/tracks 的写成了 <KeywordNotifier, String>
//   ，统一。
final artistsKeywordProvider = NotifierProvider(KeywordNotifier.new);
