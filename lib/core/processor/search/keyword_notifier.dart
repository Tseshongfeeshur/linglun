import 'package:flutter_riverpod/flutter_riverpod.dart';

class KeywordNotifier extends Notifier<String> {
  @override
  build() {
    return '';
  }

  // TODO: [naming] 这是 setter，不是回调 → setKeyword。
  void onChanged(String keyword) {
    state = keyword;
  }
}
