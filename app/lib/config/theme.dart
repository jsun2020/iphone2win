import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:localsend_app/gen/strings.g.dart';
import 'package:localsend_app/model/persistence/color_mode.dart';
import 'package:localsend_app/provider/device_info_provider.dart';
import 'package:localsend_app/util/native/platform_check.dart';
import 'package:localsend_app/util/ui/dynamic_colors.dart';
import 'package:refena_flutter/refena_flutter.dart';
import 'package:yaru/yaru.dart' as yaru;

/// Corner radius used for inputs, small buttons and chips.
const double appleSmallRadius = 10;

/// Corner radius used for cards, dialogs, buttons and list groups.
const double appleRadius = 14;

final _borderRadius = BorderRadius.circular(appleSmallRadius);

/// On desktop, we need to add additional padding to achieve the same visual appearance as on mobile
double get desktopPaddingFix => checkPlatformIsDesktop() ? 8 : 0;

/// Apple system colors (iOS Human Interface Guidelines).
abstract final class AppleColors {
  // Accents
  static const blueLight = Color(0xFF007AFF);
  static const blueDark = Color(0xFF0A84FF);
  static const greenLight = Color(0xFF34C759);
  static const greenDark = Color(0xFF30D158);
  static const redLight = Color(0xFFFF3B30);
  static const redDark = Color(0xFFFF453A);
  static const orangeLight = Color(0xFFFF9500);
  static const orangeDark = Color(0xFFFF9F0A);

  // Backgrounds
  static const groupedBackgroundLight = Color(0xFFF2F2F7);
  static const groupedBackgroundDark = Color(0xFF000000);
  static const cardLight = Color(0xFFFFFFFF);
  static const cardDark = Color(0xFF1C1C1E);
  static const elevatedLight = Color(0xFFFFFFFF);
  static const elevatedDark = Color(0xFF2C2C2E);

  // Fills & separators
  static const fillLight = Color(0xFFF2F2F7);
  static const fillDark = Color(0xFF2C2C2E);
  static const secondaryFillLight = Color(0xFFE5E5EA);
  static const secondaryFillDark = Color(0xFF3A3A3C);
  static const separatorLight = Color(0xFFD1D1D6);
  static const separatorDark = Color(0xFF38383A);

  // Labels
  static const secondaryLabelLight = Color(0xFF6C6C70);
  static const secondaryLabelDark = Color(0xFF98989D);
  static const tertiaryLabel = Color(0xFF8E8E93);
}

ThemeData getTheme(ColorMode colorMode, Brightness brightness, DynamicColors? dynamicColors) {
  if (colorMode == ColorMode.yaru) {
    return _getYaruTheme(brightness);
  }

  final colorScheme = _determineColorScheme(colorMode, brightness, dynamicColors);
  final isDark = brightness == Brightness.dark;

  // https://github.com/localsend/localsend/issues/52
  final String? fontFamily;
  if (checkPlatform([TargetPlatform.windows])) {
    fontFamily = switch (LocaleSettings.currentLocale) {
      AppLocale.ja => 'Yu Gothic UI',
      AppLocale.ko => 'Malgun Gothic',
      AppLocale.zhCn => 'Microsoft YaHei UI',
      AppLocale.zhHk || AppLocale.zhTw => 'Microsoft JhengHei UI',
      _ => 'Segoe UI Variable Display',
    };
  } else if (checkPlatform([TargetPlatform.linux])) {
    fontFamily = switch (LocaleSettings.currentLocale) {
      AppLocale.ja => 'Noto Sans CJK JP',
      AppLocale.ko => 'Noto Sans CJK KR',
      AppLocale.zhCn => 'Noto Sans CJK SC',
      AppLocale.zhHk || AppLocale.zhTw => 'Noto Sans CJK TC',
      _ => 'Noto Sans',
    };
  } else {
    fontFamily = null;
  }

  final inputFill = isDark ? AppleColors.fillDark : AppleColors.fillLight;
  final secondaryLabel = colorScheme.onSurfaceVariant;
  final cardShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(appleRadius));
  final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  final buttonPadding = EdgeInsets.symmetric(horizontal: 18, vertical: 10 + desktopPaddingFix / 2);

  OutlineInputBorder inputBorder([Color? color, double width = 0]) {
    return OutlineInputBorder(
      borderSide: color == null ? BorderSide.none : BorderSide(color: color, width: width),
      borderRadius: _borderRadius,
    );
  }

  return ThemeData(
    colorScheme: colorScheme,
    useMaterial3: true,
    fontFamily: fontFamily,
    scaffoldBackgroundColor: colorScheme.surface,
    canvasColor: colorScheme.surface,
    splashFactory: NoSplash.splashFactory,
    highlightColor: colorScheme.onSurface.withValues(alpha: isDark ? 0.10 : 0.06),
    hoverColor: colorScheme.onSurface.withValues(alpha: 0.05),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
        TargetPlatform.fuchsia: CupertinoPageTransitionsBuilder(),
      },
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: colorScheme.primary),
      actionsIconTheme: IconThemeData(color: colorScheme.primary),
      titleTextStyle: TextStyle(
        color: colorScheme.onSurface,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        fontFamily: fontFamily,
      ),
      systemOverlayStyle: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
    ),
    cardTheme: CardThemeData(
      color: colorScheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      elevation: 0,
      shape: cardShape,
      clipBehavior: Clip.antiAlias,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colorScheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: cardShape,
      titleTextStyle: TextStyle(
        color: colorScheme.onSurface,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        fontFamily: fontFamily,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colorScheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: colorScheme.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(appleRadius + 4)),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: colorScheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.25),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dividerTheme: DividerThemeData(
      color: colorScheme.outlineVariant,
      thickness: 0.5,
      space: 1,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: colorScheme.primary,
      shape: RoundedRectangleBorder(borderRadius: _borderRadius),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: isDark ? AppleColors.secondaryFillDark : const Color(0xFF2C2C2E),
      contentTextStyle: const TextStyle(color: Colors.white, fontSize: 15),
      actionTextColor: isDark ? AppleColors.blueDark : const Color(0xFF64B5FF),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.all(Colors.white),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return isDark ? AppleColors.greenDark : AppleColors.greenLight;
        }
        return isDark ? const Color(0xFF39393D) : const Color(0xFFE9E9EA);
      }),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      // An icon (even an empty one) makes the thumb full-size in every state, like iOS.
      thumbIcon: WidgetStateProperty.all(const Icon(null)),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      side: BorderSide(color: colorScheme.outline, width: 1.5),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: colorScheme.primary,
      linearTrackColor: colorScheme.secondaryContainer,
      linearMinHeight: 4,
      circularTrackColor: Colors.transparent,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 62,
      elevation: 0,
      backgroundColor: colorScheme.surfaceContainerLow.withValues(alpha: 0.96),
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      indicatorColor: Colors.transparent,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: 26,
          color: selected ? colorScheme.primary : AppleColors.tertiaryLabel,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: selected ? colorScheme.primary : AppleColors.tertiaryLabel,
        );
      }),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: colorScheme.surfaceContainerLow,
      elevation: 0,
      indicatorColor: colorScheme.primary.withValues(alpha: isDark ? 0.22 : 0.12),
      indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      selectedIconTheme: IconThemeData(color: colorScheme.primary, size: 24),
      unselectedIconTheme: IconThemeData(color: secondaryLabel, size: 24),
      selectedLabelTextStyle: TextStyle(color: colorScheme.primary, fontSize: 15, fontWeight: FontWeight.w600),
      unselectedLabelTextStyle: TextStyle(color: secondaryLabel, fontSize: 15, fontWeight: FontWeight.w500),
      useIndicator: true,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: inputFill,
      border: inputBorder(),
      enabledBorder: inputBorder(),
      focusedBorder: inputBorder(colorScheme.primary, 1.5),
      errorBorder: inputBorder(colorScheme.error, 1),
      focusedErrorBorder: inputBorder(colorScheme.error, 1.5),
      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        disabledBackgroundColor: colorScheme.onSurface.withValues(alpha: 0.12),
        disabledForegroundColor: colorScheme.onSurface.withValues(alpha: 0.38),
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: buttonShape,
        padding: buttonPadding,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: buttonShape,
        padding: buttonPadding,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    // "Tinted" button style, as used throughout iOS.
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: colorScheme.primary,
        backgroundColor: colorScheme.primary.withValues(alpha: isDark ? 0.20 : 0.10),
        disabledForegroundColor: colorScheme.onSurface.withValues(alpha: 0.38),
        side: BorderSide.none,
        shape: buttonShape,
        padding: buttonPadding,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colorScheme.primary,
        shape: buttonShape,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8 + desktopPaddingFix),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: colorScheme.primary,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        side: WidgetStateProperty.all(BorderSide(color: colorScheme.outlineVariant, width: 0.5)),
        shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected) ? colorScheme.primary : colorScheme.surfaceContainerLow;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected) ? colorScheme.onPrimary : colorScheme.onSurface;
        }),
        textStyle: WidgetStateProperty.all(const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: isDark ? AppleColors.secondaryFillDark : const Color(0xFF3A3A3C),
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: const TextStyle(color: Colors.white, fontSize: 12),
    ),
  );
}

Future<void> updateSystemOverlayStyle(BuildContext context) async {
  final brightness = Theme.of(context).brightness;
  await updateSystemOverlayStyleWithBrightness(brightness);
}

Future<void> updateSystemOverlayStyleWithBrightness(Brightness brightness) async {
  if (checkPlatform([TargetPlatform.android])) {
    // See https://github.com/flutter/flutter/issues/90098
    final darkMode = brightness == Brightness.dark;
    final androidSdkInt = RefenaScope.defaultRef.read(deviceInfoProvider).androidSdkInt ?? 0;
    final bool edgeToEdge = androidSdkInt >= 29;

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge); // ignore: unawaited_futures

    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: brightness == Brightness.light ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: edgeToEdge ? Colors.transparent : (darkMode ? Colors.black : Colors.white),
        systemNavigationBarContrastEnforced: false,
        systemNavigationBarIconBrightness: darkMode ? Brightness.light : Brightness.dark,
      ),
    );
  } else {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarBrightness: brightness, // iOS
        statusBarColor: Colors.transparent, // Not relevant to this issue
      ),
    );
  }
}

extension ThemeDataExt on ThemeData {
  /// This is the actual [cardColor] being used.
  Color get cardColorWithElevation {
    return ElevationOverlay.applySurfaceTint(cardColor, colorScheme.surfaceTint, 1);
  }

  /// Small grey caption used above grouped sections (like iOS "footnote" headers).
  TextStyle get sectionTitleStyle {
    return TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
      color: colorScheme.onSurfaceVariant,
    );
  }
}

extension ColorSchemeExt on ColorScheme {
  Color get warning {
    return brightness == Brightness.dark ? AppleColors.orangeDark : AppleColors.orangeLight;
  }

  Color get success {
    return brightness == Brightness.dark ? AppleColors.greenDark : AppleColors.greenLight;
  }

  /// The background color for cards and buttons that sit on top of the grouped background.
  Color? get secondaryContainerIfDark {
    return surfaceContainerLow;
  }

  Color? get onSecondaryContainerIfDark {
    return onSurface;
  }
}

extension InputDecorationThemeExt on InputDecorationThemeData {
  BorderRadius get borderRadius => _borderRadius;
}

ColorScheme _determineColorScheme(ColorMode mode, Brightness brightness, DynamicColors? dynamicColors) {
  final isDark = brightness == Brightness.dark;

  final accent = isDark ? AppleColors.blueDark : AppleColors.blueLight;
  final card = isDark ? AppleColors.cardDark : AppleColors.cardLight;
  final elevated = isDark ? AppleColors.elevatedDark : AppleColors.elevatedLight;
  final background = isDark ? AppleColors.groupedBackgroundDark : AppleColors.groupedBackgroundLight;
  final secondaryFill = isDark ? AppleColors.secondaryFillDark : AppleColors.secondaryFillLight;
  final separator = isDark ? AppleColors.separatorDark : AppleColors.separatorLight;
  final secondaryLabel = isDark ? AppleColors.secondaryLabelDark : AppleColors.secondaryLabelLight;
  final label = isDark ? Colors.white : Colors.black;

  var primary = accent;
  var onPrimary = Colors.white;

  // "System" color mode keeps the platform accent color, everything else stays Apple-like.
  if (mode == ColorMode.system) {
    final platformScheme = isDark ? dynamicColors?.dark : dynamicColors?.light;
    if (platformScheme != null) {
      primary = platformScheme.primary;
      onPrimary = platformScheme.onPrimary;
    }
  }

  final base = ColorScheme.fromSeed(seedColor: primary, brightness: brightness);

  return base.copyWith(
    primary: primary,
    onPrimary: onPrimary,
    primaryContainer: primary.withValues(alpha: isDark ? 0.25 : 0.12),
    onPrimaryContainer: primary,
    secondary: AppleColors.tertiaryLabel,
    onSecondary: Colors.white,
    secondaryContainer: secondaryFill,
    onSecondaryContainer: label,
    tertiary: isDark ? AppleColors.greenDark : AppleColors.greenLight,
    error: isDark ? AppleColors.redDark : AppleColors.redLight,
    onError: Colors.white,
    surface: mode == ColorMode.oled ? Colors.black : background,
    onSurface: label,
    onSurfaceVariant: secondaryLabel,
    surfaceTint: Colors.transparent,
    surfaceDim: background,
    surfaceBright: elevated,
    surfaceContainerLowest: background,
    surfaceContainerLow: card,
    surfaceContainer: card,
    surfaceContainerHigh: elevated,
    surfaceContainerHighest: secondaryFill,
    outline: isDark ? const Color(0xFF636366) : const Color(0xFFAEAEB2),
    outlineVariant: separator,
    inverseSurface: isDark ? Colors.white : const Color(0xFF1C1C1E),
    onInverseSurface: isDark ? Colors.black : Colors.white,
    inversePrimary: primary,
    shadow: Colors.black,
    scrim: Colors.black,
  );
}

ThemeData _getYaruTheme(Brightness brightness) {
  final baseTheme = brightness == Brightness.light ? yaru.yaruLight : yaru.yaruDark;
  final colorScheme = baseTheme.colorScheme;

  final lightInputBorder = OutlineInputBorder(
    borderSide: BorderSide(color: colorScheme.secondaryContainer),
    borderRadius: _borderRadius,
  );

  final darkInputBorder = OutlineInputBorder(
    borderSide: BorderSide(color: colorScheme.secondaryContainer),
    borderRadius: _borderRadius,
  );

  return baseTheme.copyWith(
    navigationBarTheme: colorScheme.brightness == Brightness.dark
        ? NavigationBarThemeData(
            iconTheme: WidgetStateProperty.all(const IconThemeData(color: Colors.white)),
          )
        : null,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colorScheme.secondaryContainer,
      border: colorScheme.brightness == Brightness.light ? lightInputBorder : darkInputBorder,
      focusedBorder: colorScheme.brightness == Brightness.light ? lightInputBorder : darkInputBorder,
      enabledBorder: colorScheme.brightness == Brightness.light ? lightInputBorder : darkInputBorder,
      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: colorScheme.brightness == Brightness.dark ? Colors.white : null,
        padding: checkPlatformIsDesktop() ? const EdgeInsets.all(16) : const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        padding: checkPlatformIsDesktop() ? const EdgeInsets.all(16) : const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    ),
  );
}
