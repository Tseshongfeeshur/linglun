import 'package:flutter_riverpod/flutter_riverpod.dart';

class _KeywordNotifier extends Notifier<String> {
  @override
  build() {
    return '';
  }

  void onChanged(String keyword) {
    state = keyword;
  }
}

final keywordProvider = NotifierProvider<_KeywordNotifier, String>(
  _KeywordNotifier.new,
);
