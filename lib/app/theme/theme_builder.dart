import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart';

ThemeData buildTheme(Color seed, Brightness brightness) {
  final colors = FlexSchemeColor(primary: seed, secondary: seed);
  const keyColors = FlexKeyColors(
    useKeyColors: true, // 种子生成
    useSecondary: false, // 关闭双种子，由主种子推导
    useTertiary: false, // 关闭三种子，由主种子推导
  );
  final tones = FlexTones.material(brightness);
  const subThemesData = FlexSubThemesData(
    interactionEffects: true,
    useMaterial3Typography: true,
  );
  const splashFactory = InkSparkle.splashFactory;

  return brightness == Brightness.light
      ? FlexThemeData.light(
          colors: colors,
          keyColors: keyColors,
          tones: tones,
          subThemesData: subThemesData,
          splashFactory: splashFactory,
        )
      : FlexThemeData.dark(
          colors: colors,
          keyColors: keyColors,
          tones: tones,
          subThemesData: subThemesData,
          splashFactory: splashFactory,
        );
}
