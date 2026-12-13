import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart';

const keyColors = FlexKeyColors(
  useKeyColors: true, // 种子生成
  useSecondary: false, // 关闭双种子，由主种子推导
  useTertiary: false, // 关闭三种子，由主种子推导
);

ThemeData buildTheme(Color seed, Brightness brightness) {
  return FlexThemeData.dark(
    colors: FlexSchemeColor(primary: seed, secondary: seed),
    keyColors: keyColors,
    tones: FlexTones.material(brightness),
    useMaterial3: true,
    subThemesData: const FlexSubThemesData(
      interactionEffects: true,
      useMaterial3Typography: true,
    ),
    splashFactory: InkSparkle.splashFactory,
  );
}
