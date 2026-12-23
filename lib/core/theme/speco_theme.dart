import 'package:material_ui/material_ui.dart';

import 'speco_colors.dart';

/// Spacing, radius and motion tokens (spec 1.5 and 1.6).
abstract final class Gap {
  static const double x1 = 4, x2 = 8, x3 = 12, x4 = 16, x5 = 20, x6 = 24;
}

abstract final class Corner {
  static const double ruler = 4, tile = 10, field = 12, card = 14, hero = 18;
  static const double sheet = 24;
}

abstract final class Motion {
  static const quick = Duration(milliseconds: 120);
  static const settle = Duration(milliseconds: 280);
}

const _tnum = [FontFeature.tabularFigures()];

/// Type styles from spec 1.4. Numeric styles use tabular figures.
abstract final class SpecoText {
  static const readout = TextStyle(
    fontSize: 36,
    height: 44 / 36,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
    fontFeatures: _tnum,
  );
  static const headline = TextStyle(
    fontSize: 25,
    height: 32 / 25,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );
  static const section = TextStyle(
    letterSpacing: 0,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w600,
  );
  static const card = TextStyle(
    letterSpacing: 0,
    fontSize: 15,
    height: 21 / 15,
    fontWeight: FontWeight.w500,
  );
  static const body = TextStyle(
    letterSpacing: 0,
    fontSize: 15,
    height: 21 / 15,
  );
  static const small = TextStyle(
    letterSpacing: 0,
    fontSize: 13,
    height: 18 / 13,
  );
  static const button = TextStyle(
    letterSpacing: 0,
    fontSize: 16,
    height: 20 / 16,
    fontWeight: FontWeight.w600,
  );
  static const label = TextStyle(
    letterSpacing: 0,
    fontSize: 13,
    height: 17 / 13,
    fontWeight: FontWeight.w500,
  );
  static const pill = TextStyle(
    letterSpacing: 0,
    fontSize: 12.5,
    height: 18 / 12.5,
    fontWeight: FontWeight.w600,
    fontFeatures: _tnum,
  );
  static const input = TextStyle(
    letterSpacing: 0,
    fontSize: 17,
    height: 22 / 17,
    fontWeight: FontWeight.w500,
    fontFeatures: _tnum,
  );
  static const value = TextStyle(
    letterSpacing: 0,
    fontSize: 15,
    height: 21 / 15,
    fontWeight: FontWeight.w600,
    fontFeatures: _tnum,
  );

  /// Inter's contextual alternates draw "200x230" as "200×230", which would
  /// misstate a real file name.
  static const fileName = TextStyle(
    letterSpacing: 0,
    fontSize: 15,
    height: 21 / 15,
    fontFeatures: [FontFeature.disable('calt')],
  );
}

extension SpecoContext on BuildContext {
  SpecoColors get colors => Theme.of(this).extension<SpecoColors>()!;
}

ThemeData specoTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final c = dark ? SpecoColors.dark : SpecoColors.light;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.primary,
    onPrimary: c.onPrimary,
    primaryContainer: c.primaryContainer,
    onPrimaryContainer: c.onPrimaryContainer,
    secondary: c.primary,
    onSecondary: c.onPrimary,
    tertiary: c.custom,
    onTertiary: c.onCustom,
    tertiaryContainer: c.customContainer,
    onTertiaryContainer: c.onCustomContainer,
    error: c.over,
    onError: c.onOver,
    errorContainer: c.overContainer,
    onErrorContainer: c.onOverContainer,
    surface: c.base,
    onSurface: c.ink,
    onSurfaceVariant: c.inkMuted,
    surfaceContainerLow: c.sheet,
    surfaceContainer: c.card,
    surfaceContainerHigh: c.sheet,
    surfaceContainerHighest: c.container,
    outline: c.outline,
    outlineVariant: c.hairline,
    inverseSurface: c.customContainer,
    onInverseSurface: c.onCustomContainer,
    inversePrimary: SpecoColors.onHeroMuted,
  );
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(Corner.field),
        borderSide: BorderSide(color: color, width: width),
      );
  final shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(Corner.card),
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: c.base,
    splashFactory: InkSparkle.splashFactory,
    extensions: [c],
    dividerTheme: DividerThemeData(color: c.hairline, thickness: 1, space: 1),
    iconTheme: IconThemeData(color: c.ink, size: 24),
    textTheme: const TextTheme(
      headlineSmall: SpecoText.headline,
      titleMedium: SpecoText.section,
      bodyLarge: SpecoText.body,
      bodyMedium: SpecoText.body,
      bodySmall: SpecoText.small,
      labelLarge: SpecoText.button,
    ).apply(bodyColor: c.ink, displayColor: c.ink),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      hintStyle: SpecoText.body.copyWith(color: c.inkMuted),
      errorMaxLines: 3,
      errorStyle: SpecoText.small.copyWith(color: c.over),
      border: border(c.outline),
      enabledBorder: border(c.outline),
      focusedBorder: border(c.primary, 2),
      errorBorder: border(c.over, 1.5),
      focusedErrorBorder: border(c.over, 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        textStyle: SpecoText.button.copyWith(fontFamily: 'Inter'),
        shape: shape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 52),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        backgroundColor: c.card,
        foregroundColor: c.ink,
        side: BorderSide(color: c.outline),
        textStyle: SpecoText.button.copyWith(fontFamily: 'Inter'),
        shape: shape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        foregroundColor: c.primary,
        textStyle: SpecoText.button.copyWith(fontSize: 15, fontFamily: 'Inter'),
        shape: shape,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.sheet,
      modalBackgroundColor: c.sheet,
      dragHandleColor: c.outline,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 560),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Corner.sheet)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.sheet,
      titleTextStyle: SpecoText.section.copyWith(
        color: c.ink,
        fontFamily: 'Inter',
        fontSize: 18,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.customContainer,
      actionTextColor: c.onCustomContainer,
      contentTextStyle: SpecoText.body.copyWith(
        color: c.onCustomContainer,
        fontFamily: 'Inter',
      ),
      shape: shape,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.onPrimary : c.outline,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.primary : c.container,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.primary : c.outline,
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: c.primary,
      inactiveTrackColor: c.hairline,
      thumbColor: c.primary,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primary),
  );
}
