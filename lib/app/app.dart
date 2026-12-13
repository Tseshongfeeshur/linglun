import 'package:linglun/app/theme/theme_builder.dart';
import 'package:linglun/app/frame/frame.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_theme/system_theme.dart';

class App extends StatelessWidget {
  final SystemAccentColor color;
  const new({super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    // TODO: 计划后续接 Go Router，届时由路由驱动页面切换。
    return MaterialApp(
      theme: buildTheme(color.accent, Brightness.light),
      darkTheme: buildTheme(color.accent, Brightness.dark),
      themeMode: ThemeMode.system,
      home: const Frame(),
    );
  }
}
