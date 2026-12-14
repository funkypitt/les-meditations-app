// Copyright 2020 Ben Hills and the project contributors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Warm parchment and espresso palette shared with enpleineconscience.ch:
/// soft parchment ground (#FAF7F4), linen cards (#F1EDEA), warm dark charcoal
/// at night (#1A1412), and the logo burgundy (#5C1010) for playback accents.
class Palette {
  final Color ground; // scaffold, app bar, sheets
  final Color tint; // soft surfaces: cards, chips, quiet buttons
  final Color tintStrong; // pressed / selected surfaces, nav indicator
  final Color ink; // primary text
  final Color inkSoft; // secondary text, icons
  final Color line; // hairline dividers, card borders
  final Color accent; // burgundy: play, progress
  final Color onAccent;
  final Brightness brightness;

  const Palette({
    required this.ground,
    required this.tint,
    required this.tintStrong,
    required this.ink,
    required this.inkSoft,
    required this.line,
    required this.accent,
    required this.onAccent,
    required this.brightness,
  });

  static const light = Palette(
    ground: Color(0xFFFAF7F4),
    tint: Color(0xFFF1EDEA),
    tintStrong: Color(0xFFE7DDD3),
    ink: Color(0xFF3A261E),
    inkSoft: Color(0xFF7A635A),
    line: Color(0xFFE2D7CD),
    accent: Color(0xFF5C1010),
    onAccent: Color(0xFFFFFFFF),
    brightness: Brightness.light,
  );

  static const dark = Palette(
    ground: Color(0xFF1A1412),
    tint: Color(0xFF251D1A),
    tintStrong: Color(0xFF332824),
    ink: Color(0xFFF4EDE8),
    inkSoft: Color(0xFFB5A49B),
    line: Color(0xFF3A2F2B),
    accent: Color(0xFFC95B58),
    onAccent: Color(0xFFFFFFFF),
    brightness: Brightness.dark,
  );

  static Palette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

TextTheme _textTheme(Palette p) {
  // Fraunces SemiBold for display/section titles (matching enpleineconscience.ch),
  // platform sans for body copy and episode lists for effortless reading.
  TextStyle s(
    double size,
    double height,
    FontWeight weight, {
    Color? color,
    double spacing = 0,
    String? family,
  }) =>
      TextStyle(
        fontFamily: family,
        fontSize: size,
        height: height / size,
        fontWeight: weight,
        color: color ?? p.ink,
        letterSpacing: spacing,
      );

  return TextTheme(
    displayLarge: s(40, 48, FontWeight.w600, family: 'Fraunces'),
    displayMedium: s(34, 42, FontWeight.w600, family: 'Fraunces'),
    displaySmall: s(30, 38, FontWeight.w600, family: 'Fraunces'),
    headlineLarge: s(28, 36, FontWeight.w600, family: 'Fraunces'),
    headlineMedium: s(24, 32, FontWeight.w600, family: 'Fraunces'),
    headlineSmall: s(22, 30, FontWeight.w600, family: 'Fraunces'),
    titleLarge: s(23, 30, FontWeight.w600, family: 'Fraunces'),
    titleMedium: s(19, 26, FontWeight.w600, family: 'Fraunces'),
    titleSmall: s(17, 24, FontWeight.w400),
    bodyLarge: s(18, 26, FontWeight.w400),
    bodyMedium: s(17, 25, FontWeight.w400),
    bodySmall: s(15, 21, FontWeight.w400, color: p.inkSoft),
    labelLarge: s(17, 24, FontWeight.w700),
    labelMedium: s(15, 21, FontWeight.w400),
    labelSmall: s(14, 19, FontWeight.w400, color: p.inkSoft),
  );
}

ThemeData _buildTheme(Palette p) {
  final isDark = p.brightness == Brightness.dark;
  final textTheme = _textTheme(p);

  final colorScheme = ColorScheme(
    brightness: p.brightness,
    primary: p.accent,
    onPrimary: p.onAccent,
    primaryContainer: p.tintStrong,
    onPrimaryContainer: p.ink,
    secondary: p.inkSoft,
    onSecondary: p.ground,
    secondaryContainer: p.tintStrong,
    onSecondaryContainer: p.ink,
    tertiary: p.inkSoft,
    onTertiary: p.ground,
    tertiaryContainer: p.tint,
    onTertiaryContainer: p.ink,
    error: isDark ? const Color(0xFFE0827E) : const Color(0xFFB3261E),
    onError: p.ground,
    errorContainer: isDark ? const Color(0xFF5A2321) : const Color(0xFFF9DEDC),
    onErrorContainer: p.ink,
    surface: p.ground,
    onSurface: p.ink,
    surfaceDim: p.tint,
    surfaceBright: p.ground,
    surfaceContainerLowest: p.ground,
    surfaceContainerLow: p.ground,
    surfaceContainer: p.tint,
    surfaceContainerHigh: p.tint,
    surfaceContainerHighest: p.tintStrong,
    onSurfaceVariant: p.inkSoft,
    outline: p.inkSoft,
    outlineVariant: p.line,
    shadow: Colors.transparent,
    scrim: Colors.black54,
    inverseSurface: p.ink,
    onInverseSurface: p.ground,
    inversePrimary: p.tintStrong,
    surfaceTint: Colors.transparent,
  );

  final base = ThemeData(
    useMaterial3: true,
    brightness: p.brightness,
    colorScheme: colorScheme,
    textTheme: textTheme,
    primaryTextTheme: textTheme,
  );

  final overlay = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
    statusBarBrightness: p.brightness,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
    systemNavigationBarContrastEnforced: false,
  );

  return base.copyWith(
    // Legacy properties still read across the widgets.
    primaryColor: p.accent,
    primaryColorLight: p.tintStrong,
    primaryColorDark: p.accent,
    canvasColor: p.ground,
    scaffoldBackgroundColor: p.ground,
    cardColor: p.tint,
    dividerColor: p.line,
    highlightColor: p.tintStrong,
    splashColor: p.tintStrong.withValues(alpha: 0.6),
    splashFactory: InkRipple.splashFactory,
    unselectedWidgetColor: p.inkSoft,
    disabledColor: p.inkSoft.withValues(alpha: 0.4),
    secondaryHeaderColor: p.ground,
    hintColor: p.inkSoft,
    iconTheme: IconThemeData(color: p.ink, size: 24),
    primaryIconTheme: IconThemeData(color: p.ink, size: 24),
    dividerTheme: DividerThemeData(color: p.line, thickness: 1, space: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: p.ground,
      foregroundColor: p.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: p.ink),
      titleTextStyle: textTheme.titleMedium,
      systemOverlayStyle: overlay,
    ),
    bottomAppBarTheme: BottomAppBarThemeData(color: p.ground, elevation: 0, surfaceTintColor: Colors.transparent),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.ground,
      surfaceTintColor: Colors.transparent,
      indicatorColor: Colors.transparent,
      elevation: 0,
      height: 72,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => textTheme.labelMedium!.copyWith(
          color: states.contains(WidgetState.selected) ? p.ink : p.inkSoft,
          fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(color: states.contains(WidgetState.selected) ? p.ink : p.inkSoft),
      ),
    ),
    cardTheme: CardThemeData(
      color: p.tint,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: p.inkSoft,
      textColor: p.ink,
      titleTextStyle: textTheme.bodyLarge,
      subtitleTextStyle: textTheme.bodySmall,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.ground,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      titleTextStyle: textTheme.titleLarge,
      contentTextStyle: textTheme.bodyMedium,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.ground,
      modalBackgroundColor: p.ground,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(),
      dragHandleColor: p.tintStrong,
      showDragHandle: false,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: p.ground,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      textStyle: textTheme.bodyMedium,
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: p.ink,
      unselectedLabelColor: p.inkSoft,
      labelStyle: textTheme.titleSmall,
      unselectedLabelStyle: textTheme.titleSmall,
      indicatorColor: p.accent,
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: Colors.transparent,
      overlayColor: WidgetStatePropertyAll(p.tint),
    ),
    sliderTheme: SliderThemeData(
      trackHeight: 6,
      activeTrackColor: p.accent,
      inactiveTrackColor: p.tintStrong,
      secondaryActiveTrackColor: p.tintStrong,
      thumbColor: p.accent,
      overlayColor: p.accent.withValues(alpha: 0.12),
      valueIndicatorColor: p.ink,
      valueIndicatorTextStyle: textTheme.labelMedium!.copyWith(color: p.ground),
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8, disabledThumbRadius: 8, elevation: 0),
      trackShape: const RoundedRectSliderTrackShape(),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: p.accent, linearTrackColor: p.tintStrong),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.accent,
        textStyle: textTheme.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.ink,
        side: BorderSide(color: p.tintStrong),
        textStyle: textTheme.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.accent,
        foregroundColor: p.onAccent,
        textStyle: textTheme.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: p.tint,
        foregroundColor: p.ink,
        elevation: 0,
        shadowColor: Colors.transparent,
        textStyle: textTheme.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: p.ink, highlightColor: p.tintStrong),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? p.onAccent : p.inkSoft),
      trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? p.accent : p.tintStrong),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? p.accent : Colors.transparent),
      checkColor: WidgetStatePropertyAll(p.onAccent),
      side: BorderSide(color: p.inkSoft, width: 1.5),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? p.accent : p.inkSoft),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: p.tint,
      selectedColor: p.tintStrong,
      labelStyle: textTheme.labelMedium,
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.tint,
      hintStyle: textTheme.bodyMedium!.copyWith(color: p.inkSoft),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: p.accent)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: p.ink,
      contentTextStyle: textTheme.bodyMedium!.copyWith(color: p.ground),
      actionTextColor: p.tintStrong,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(color: p.ink, borderRadius: BorderRadius.circular(8)),
      textStyle: textTheme.labelMedium!.copyWith(color: p.ground),
    ),
  );
}

final ThemeData _lightTheme = _buildTheme(Palette.light);
final ThemeData _darkTheme = _buildTheme(Palette.dark);

class Themes {
  final ThemeData themeData;

  Themes({required this.themeData});

  factory Themes.lightTheme() {
    return Themes(themeData: _lightTheme);
  }

  factory Themes.darkTheme() {
    return Themes(themeData: _darkTheme);
  }
}
