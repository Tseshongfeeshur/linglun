import 'package:linglun/app/app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:system_theme/system_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 加载强调色
  SystemTheme.fallbackColor = const Color(0xFF581BFF);
  await SystemTheme.accentColor.load();

  runApp(
    ProviderScope(
      child: SystemThemeBuilder(
        builder: (context, color) {
          return App(color: color);
        },
      ),
    ),
  );
}
