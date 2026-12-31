import 'package:material_ui/material_ui.dart';

/// 抽屉里的一个页面项：路径、标题、两种状态的图标。
class DrawerDestination {
  final String name;
  final String title;
  final IconData icon;
  final IconData selectedIcon;

  new({
    required this.name,
    required this.title,
    required this.icon,
    required this.selectedIcon,
  });
}
