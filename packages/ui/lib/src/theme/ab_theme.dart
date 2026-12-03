import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../tokens/ab_tokens.g.dart';

/// Text styles with the brand family applied. Read with `context.text.titleMd`.
@immutable
class AbTextStyles extends ThemeExtension<AbTextStyles> {
  const AbTextStyles._(this._styles);

  factory AbTextStyles.build({String? fontFamily, List<String>? fallback, required Color color}) {
    final styles = <String, TextStyle>{
      for (final e in AbTypeScale.all.entries)
        e.key: e.value.copyWith(fontFamily: fontFamily, fontFamilyFallback: fallback, color: color),
    };
    // Prices, countdowns and KPIs line up when digits are tabular.
    for (final k in ['price', 'price-sm', 'order-code', 'kpi']) {
      styles[k] = styles[k]!.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    }
    return AbTextStyles._(styles);
  }

  final Map<String, TextStyle> _styles;

  TextStyle get display => _styles['display']!;
  TextStyle get headline => _styles['headline']!;
  TextStyle get titleLg => _styles['title-lg']!;
  TextStyle get titleMd => _styles['title-md']!;
  TextStyle get titleSm => _styles['title-sm']!;
  TextStyle get body => _styles['body']!;
  TextStyle get bodySm => _styles['body-sm']!;
  TextStyle get label => _styles['label']!;
  TextStyle get labelSm => _styles['label-sm']!;
  TextStyle get caption => _styles['caption']!;
  TextStyle get micro => _styles['micro']!;
  TextStyle get price => _styles['price']!;
  TextStyle get priceSm => _styles['price-sm']!;
  TextStyle get orderCode => _styles['order-code']!;
  TextStyle get kpi => _styles['kpi']!;

  @override
  AbTextStyles copyWith() => this;

  @override
  AbTextStyles lerp(ThemeExtension<AbTextStyles>? other, double t) {
    if (other is! AbTextStyles) return this;
    return AbTextStyles._({for (final k in _styles.keys) k: TextStyle.lerp(_styles[k], other._styles[k], t)!});
  }
}

/// Builds the Material theme from the generated tokens (components.md §1).
abstract final class AbTheme {
  /// [useBrandFonts] loads Poppins and Noto Sans Ethiopic through google_fonts.
  /// Tests pass false so nothing is fetched. Before release, bundle the font
  /// files as assets and disable runtime fetching (build log, M0 open items).
  static ThemeData light({bool useBrandFonts = true}) {
    const c = AbColors.light;
    final family = useBrandFonts ? GoogleFonts.poppins().fontFamily : null;
    final fallback = useBrandFonts ? [GoogleFonts.notoSansEthiopic().fontFamily!] : null;
    final text = AbTextStyles.build(fontFamily: family, fallback: fallback, color: c.text);

    final scheme = ColorScheme(
      brightness: Brightness.light,
      primary: c.accent,
      onPrimary: c.onAccent,
      primaryContainer: c.accentContainer,
      onPrimaryContainer: c.onAccentContainer,
      secondary: c.secondary,
      onSecondary: c.onSecondary,
      secondaryContainer: c.secondaryContainer,
      onSecondaryContainer: c.onSecondaryContainer,
      tertiary: c.surfaceDark,
      onTertiary: c.onDark,
      error: c.danger,
      onError: c.onDanger,
      errorContainer: c.dangerContainer,
      onErrorContainer: c.onDangerContainer,
      surface: c.surface,
      onSurface: c.text,
      onSurfaceVariant: c.textMuted,
      surfaceContainerLowest: c.surface,
      surfaceContainerLow: c.bg,
      surfaceContainer: c.surfaceSunken,
      surfaceContainerHigh: c.surfaceSunken,
      surfaceContainerHighest: c.surfaceSunken,
      outline: c.borderInput,
      outlineVariant: c.border,
      inverseSurface: c.surfaceDark,
      onInverseSurface: c.onDark,
      shadow: c.scrim,
      scrim: c.scrim,
    );

    final textTheme = TextTheme(
      displaySmall: text.display,
      headlineSmall: text.headline,
      titleLarge: text.titleLg,
      titleMedium: text.titleMd,
      titleSmall: text.titleSm,
      bodyLarge: text.body,
      bodyMedium: text.body,
      bodySmall: text.bodySm,
      labelLarge: text.label,
      labelMedium: text.labelSm,
      labelSmall: text.micro,
    );

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AbRadius.md),
      borderSide: BorderSide(color: c.borderInput),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.bg,
      fontFamily: family,
      fontFamilyFallback: fallback,
      textTheme: textTheme,
      extensions: [c, text],
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        backgroundColor: c.surface,
        foregroundColor: c.text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        toolbarHeight: AbLayout.appBar,
        titleTextStyle: text.titleMd,
      ),
      dividerTheme: DividerThemeData(color: c.border, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: AbSpace.m, vertical: AbSpace.s),
        hintStyle: text.body.copyWith(color: c.textSubtle),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(borderSide: BorderSide(color: c.focus, width: 2)),
        errorBorder: inputBorder.copyWith(borderSide: BorderSide(color: c.danger)),
        focusedErrorBorder: inputBorder.copyWith(borderSide: BorderSide(color: c.danger, width: 2)),
        errorStyle: text.caption.copyWith(color: c.danger),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStatePropertyAll(c.surface),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.accentStrong : c.borderStrong,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      radioTheme: RadioThemeData(fillColor: WidgetStatePropertyAll(c.accentStrong)),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.accentStrong : Colors.transparent,
        ),
        checkColor: WidgetStatePropertyAll(c.surface),
        side: BorderSide(color: c.borderInput, width: 1.5),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.accentStrong, linearTrackColor: c.surfaceSunken),
      tabBarTheme: TabBarThemeData(
        labelColor: c.text,
        unselectedLabelColor: c.textMuted,
        labelStyle: text.label,
        unselectedLabelStyle: text.label.copyWith(fontWeight: FontWeight.w500),
        indicatorColor: c.accentStrong,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: c.border,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: AbLayout.bottomNav,
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: c.accentContainer,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => text.labelSm.copyWith(color: s.contains(WidgetState.selected) ? c.text : c.textMuted),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(color: s.contains(WidgetState.selected) ? c.text : c.textMuted, size: AbIconSize.lg),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: c.borderStrong,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AbRadius.xl))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AbRadius.lg)),
        titleTextStyle: text.titleMd,
        contentTextStyle: text.body.copyWith(color: c.textMuted),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.surfaceDark,
        contentTextStyle: text.body.copyWith(color: c.onDark),
        actionTextColor: c.secondary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AbRadius.md)),
      ),
      focusColor: c.accentContainer,
      splashFactory: InkRipple.splashFactory,
    );
  }
}

extension AbThemeContext on BuildContext {
  AbColors get colors => Theme.of(this).extension<AbColors>()!;
  AbTextStyles get text => Theme.of(this).extension<AbTextStyles>()!;

  /// Motion that honours the OS "remove animations" setting.
  Duration motion(Duration d) => MediaQuery.disableAnimationsOf(this) ? Duration.zero : d;
}
