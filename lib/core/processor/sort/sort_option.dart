import 'package:material_ui/material_ui.dart';

abstract interface class SortOption<T> {
  String get label;
  IconData get icon;
  Comparator<T> get comparator;
}
