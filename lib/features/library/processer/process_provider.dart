import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/features/library/processer/filter/keyword_provider.dart';
import 'package:linglun/features/library/processer/sort/sort_provider.dart';
import 'package:linglun/features/library/processer/sort/sort_state.dart';

class ProcessState {
  final SortState sortState;
  final String keyword;

  new({required this.sortState, required this.keyword});

  @override
  bool operator ==(Object other) {
    return other is ProcessState &&
        sortState == other.sortState &&
        keyword == other.keyword;
  }

  @override
  int get hashCode => Object.hash(sortState, keyword);
}

final processProvider = Provider((ref) {
  final sortState = ref.watch(sortProvider);
  final keyword = ref.watch(keywordProvider);

  return ProcessState(sortState: sortState, keyword: keyword);
});
