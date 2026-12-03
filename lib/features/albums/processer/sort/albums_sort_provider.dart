import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/processer/sort_notifier.dart';
import 'package:linglun/features/library/processer/sort/sort_state.dart';

final albumsSortProvider = NotifierProvider<SortNotifier, SortState>(
  SortNotifier.new,
);
