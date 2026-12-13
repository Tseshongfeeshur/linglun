import 'package:flutter_riverpod/flutter_riverpod.dart';

class KeywordNotifier extends Notifier<String> {
  @override
  build() {
    return '';
  }

  void set(String keyword) {
    state = keyword;
  }
}
