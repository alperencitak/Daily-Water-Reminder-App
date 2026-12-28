import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The night sky of the app: deep navy with ribbons of blue and violet. It is
/// the surface of the tank, of everything the AI makes and of Plus, and its
/// blue to violet runs through buttons, the navigation and progress.
abstract final class NightSky {
  static const night = Color(0xFF090D1D);
  static const panel = Color(0xFF131A30);

  static const line = LinearGradient(
    colors: [Color(0xFF2C68FF), Color(0xFF6B4DF4), Color(0xFF9A4FF0)],
  );

  /// Bottom to top, for bars.
  static const rise = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [Color(0xFF2F6BFF), Color(0xFF8B5CF6)],
  );

  /// Lifts filled buttons off the page.
  static const glow = [
    BoxShadow(
      color: Color(0x4D4A50F0),
      blurRadius: 22,
      spreadRadius: -4,
      offset: Offset(0, 9),
    ),
  ];
}

/// Design tokens: quiet surfaces with a hint of the night sky, one indigo for
/// actions, one coral for the fish and the streak.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.page,
    required this.card,
    required this.fill,
    required this.ink,
    required this.muted,
    required this.accent,
    required this.onAccent,
    required this.action,
    required this.line,
    required this.success,
    required this.coral,
    required this.danger,
    required this.warning,
    required this.chart,
    required this.chartSoft,
  });

  final Color page;
  final Color card;

  /// Wells inside a card: fields, chips, tracks.
  final Color fill;
  final Color ink;
  final Color muted;
  final Color accent;
  final Color onAccent;

  /// Filled buttons, with white on top.
  final Color action;
  final Color line;
  final Color success;
  final Color coral;
  final Color danger;
  final Color warning;

  /// Bars that reached the goal, and those that didn't.
  final Color chart;
  final Color chartSoft;

  static const light = AppColors(
    page: Color(0xFFF4F5FC),
    card: Color(0xFFFFFFFF),
    fill: Color(0xFFEDEFF9),
    ink: Color(0xFF0B1024),
    muted: Color(0xFF596080),
    accent: Color(0xFF3F4DE6),
    onAccent: Color(0xFFFFFFFF),
    action: Color(0xFF4353EE),
    line: Color(0xFFE4E7F3),
    success: Color(0xFF0E7F55),
    coral: Color(0xFFDB4660),
    danger: Color(0xFFC4303F),
    warning: Color(0xFF9A6200),
    chart: Color(0xFF4A5CF0),
    chartSoft: Color(0xFFB9C3FB),
  );

  static const dark = AppColors(
    page: Color(0xFF070A15),
    card: Color(0xFF10162B),
    fill: Color(0xFF1A2241),
    ink: Color(0xFFF2F4FD),
    muted: Color(0xFF9BA5C6),
    accent: Color(0xFF93A2FF),
    onAccent: Color(0xFF0A1030),
    action: Color(0xFF4A59F2),
    line: Color(0xFF222B4C),
    success: Color(0xFF4CCB95),
    coral: Color(0xFFFF8095),
    danger: Color(0xFFFF8088),
    warning: Color(0xFFF0B45A),
    chart: Color(0xFF7081FF),
    chartSoft: Color(0xFF2D3872),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      page: l(page, other.page),
      card: l(card, other.card),
      fill: l(fill, other.fill),
      ink: l(ink, other.ink),
      muted: l(muted, other.muted),
      accent: l(accent, other.accent),
      onAccent: l(onAccent, other.onAccent),
      action: l(action, other.action),
      line: l(line, other.line),
      success: l(success, other.success),
      coral: l(coral, other.coral),
      danger: l(danger, other.danger),
      warning: l(warning, other.warning),
      chart: l(chart, other.chart),
      chartSoft: l(chartSoft, other.chartSoft),
    );
  }
}

extension AppThemeX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  bool get reduceMotion => MediaQuery.disableAnimationsOf(this);
  String get lang => Localizations.localeOf(this).languageCode;
}

/// Transparent system bars with icons that suit the page.
SystemUiOverlayStyle pageOverlay(BuildContext context) => context.isDark
    ? deepOverlay
    : deepOverlay.copyWith(
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarIconBrightness: Brightness.dark,
      );

/// Light icons on transparent bars, for pages that are dark in either theme.
const deepOverlay = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: Colors.transparent,
  systemNavigationBarContrastEnforced: false,
  systemNavigationBarIconBrightness: Brightness.light,
);

/// Geist is a variable font: the weight has to be passed as a font variation.
/// Larger sizes are set tighter.
TextStyle geist(
  double size,
  int weight, {
  Color? color,
  double? height,
  bool tabular = false,
}) => TextStyle(
  fontFamily: 'Geist',
  fontSize: size,
  fontWeight: FontWeight.values[(weight ~/ 100 - 1).clamp(0, 8)],
  fontVariations: [FontVariation('wght', weight.toDouble())],
  fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
  letterSpacing: switch (size) {
    >= 40 => size * -0.045,
    >= 26 => size * -0.032,
    >= 18 => size * -0.018,
    _ => size * -0.006,
  },
  color: color,
  height: height,
);

TextStyle _w(TextStyle? base, int weight) =>
    geist(base?.fontSize ?? 14, weight, height: base?.height);

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.dark ? AppColors.dark : AppColors.light;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.light.accent,
        brightness: brightness,
      ).copyWith(
        primary: c.accent,
        onPrimary: c.onAccent,
        surface: c.page,
        onSurface: c.ink,
        onSurfaceVariant: c.muted,
        surfaceContainerHighest: c.fill,
        error: c.danger,
      );
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: 'Geist',
    scaffoldBackgroundColor: c.page,
    splashFactory: InkSparkle.splashFactory,
  );
  final t = base.textTheme;
  final text = t
      .copyWith(
        headlineMedium: _w(t.headlineMedium, 600),
        headlineSmall: _w(t.headlineSmall, 600),
        titleLarge: _w(t.titleLarge, 600),
        titleMedium: _w(t.titleMedium, 600),
        titleSmall: _w(t.titleSmall, 600),
        bodyLarge: _w(t.bodyLarge, 400),
        bodyMedium: _w(t.bodyMedium, 400),
        bodySmall: _w(t.bodySmall, 400),
        labelLarge: _w(t.labelLarge, 600),
        labelMedium: _w(t.labelMedium, 500),
        labelSmall: _w(t.labelSmall, 500),
      )
      .apply(bodyColor: c.ink, displayColor: c.ink);

  Color chosen(Color yes, Color no) => WidgetStateColor.resolveWith(
    (s) => s.contains(WidgetState.selected) ? yes : no,
  );

  return base.copyWith(
    extensions: [c],
    textTheme: text,
    dialogTheme: DialogThemeData(
      backgroundColor: c.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.card,
      showDragHandle: true,
      dragHandleColor: c.line,
      dragHandleSize: const Size(36, 4),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF171E3A),
      contentTextStyle: geist(15, 500, color: Colors.white),
      actionTextColor: const Color(0xFFA9B6FF),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? const Color(0xFF5A55F2)
            : c.muted.withValues(alpha: 0.4),
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      // The same size on and off.
      thumbIcon: const WidgetStatePropertyAll(
        Icon(Icons.circle, color: Colors.white),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.fill,
      hintStyle: geist(16, 400, color: c.muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: c.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      hourMinuteColor: chosen(c.accent.withValues(alpha: 0.14), c.fill),
      hourMinuteTextColor: chosen(c.accent, c.ink),
      dayPeriodColor: chosen(c.accent.withValues(alpha: 0.14), c.card),
      dayPeriodTextColor: chosen(c.accent, c.muted),
      dayPeriodBorderSide: BorderSide(color: c.line),
      dialBackgroundColor: c.fill,
      dialHandColor: c.accent,
      dialTextColor: chosen(c.onAccent, c.ink),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.accent,
        textStyle: geist(15, 600),
      ),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      },
    ),
  );
}
