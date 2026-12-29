import 'package:material_ui/material_ui.dart';

/// Extra brand colours that Material's colour roles do not cover.
///
/// Kept as a [ThemeExtension] so widgets can read them with
/// `Theme.of(context).extension<SocioColors>()` and so they animate with the
/// rest of the theme.
class SocioColors extends ThemeExtension<SocioColors> {
  const SocioColors({
    required this.accent,
    required this.success,
    required this.warning,
    required this.danger,
    required this.stageTop,
    required this.stageBottom,
    required this.callSurface,
    required this.onStage,
    required this.speakingRing,
  });

  /// Warm secondary colour used for highlights and reactions.
  final Color accent;
  final Color success;
  final Color warning;
  final Color danger;

  /// Dark gradient used behind live stages.
  final Color stageTop;
  final Color stageBottom;

  /// Surface used by private calls.
  final Color callSurface;

  /// Text and icons drawn on top of [stageTop].
  final Color onStage;

  /// Ring drawn around the person currently speaking.
  final Color speakingRing;

  static const SocioColors light = SocioColors(
    accent: Color(0xFFFF6B4A),
    success: Color(0xFF1B7F5A),
    warning: Color(0xFF9A6700),
    danger: Color(0xFFB3261E),
    stageTop: Color(0xFF2A2350),
    stageBottom: Color(0xFF120F26),
    callSurface: Color(0xFF14121F),
    onStage: Color(0xFFF7F4FF),
    speakingRing: Color(0xFF8B7BFF),
  );

  static const SocioColors dark = SocioColors(
    accent: Color(0xFFFF8A6B),
    success: Color(0xFF52D3A0),
    warning: Color(0xFFF3C969),
    danger: Color(0xFFFFB4AB),
    stageTop: Color(0xFF241E45),
    stageBottom: Color(0xFF0B0917),
    callSurface: Color(0xFF100E1A),
    onStage: Color(0xFFF4F1FF),
    speakingRing: Color(0xFFB3A7FF),
  );

  /// Gradient used by stage backgrounds.
  LinearGradient get stageGradient => LinearGradient(
        colors: <Color>[stageTop, stageBottom],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  @override
  SocioColors copyWith({
    Color? accent,
    Color? success,
    Color? warning,
    Color? danger,
    Color? stageTop,
    Color? stageBottom,
    Color? callSurface,
    Color? onStage,
    Color? speakingRing,
  }) {
    return SocioColors(
      accent: accent ?? this.accent,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      stageTop: stageTop ?? this.stageTop,
      stageBottom: stageBottom ?? this.stageBottom,
      callSurface: callSurface ?? this.callSurface,
      onStage: onStage ?? this.onStage,
      speakingRing: speakingRing ?? this.speakingRing,
    );
  }

  @override
  SocioColors lerp(ThemeExtension<SocioColors>? other, double t) {
    if (other is! SocioColors) {
      return this;
    }
    return SocioColors(
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      success: Color.lerp(success, other.success, t) ?? success,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      danger: Color.lerp(danger, other.danger, t) ?? danger,
      stageTop: Color.lerp(stageTop, other.stageTop, t) ?? stageTop,
      stageBottom:
          Color.lerp(stageBottom, other.stageBottom, t) ?? stageBottom,
      callSurface: Color.lerp(callSurface, other.callSurface, t) ?? callSurface,
      onStage: Color.lerp(onStage, other.onStage, t) ?? onStage,
      speakingRing:
          Color.lerp(speakingRing, other.speakingRing, t) ?? speakingRing,
    );
  }
}

/// Radius and spacing tokens shared across features.
abstract final class SocioRadii {
  static const double card = 28;
  static const double panel = 24;
  static const double sheet = 32;
  static const double control = 16;
  static const double pill = 999;
}

abstract final class SocioSpace {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// Builds the app's Material 3 Expressive theme.
abstract final class SocioTheme {
  /// Violet seed that drives both colour schemes.
  static const Color seed = Color(0xFF5A4FF3);

  static const Color _lightBackground = Color(0xFFF6F4FF);
  static const Color _darkBackground = Color(0xFF0D0B16);

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  /// Brand colours for [context], with a safe fallback for previews.
  static SocioColors colorsOf(BuildContext context) =>
      Theme.of(context).extension<SocioColors>() ??
      (Theme.of(context).brightness == Brightness.dark
          ? SocioColors.dark
          : SocioColors.light);

  static ThemeData _build(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );
    final ThemeData base = ThemeData(
      colorScheme: scheme,
      brightness: brightness,
      useMaterial3: true,
      typography: Typography.material2025(),
    );

    final TextTheme text = base.textTheme.copyWith(
      displaySmall: base.textTheme.displaySmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -1.2,
        height: 1.05,
      ),
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
      ),
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      labelLarge: base.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.45),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(height: 1.45),
    );

    final ShapeBorder roundedCard = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(SocioRadii.panel),
    );

    return base.copyWith(
      scaffoldBackgroundColor:
          isDark ? _darkBackground : _lightBackground,
      textTheme: text,
      canvasColor: isDark ? _darkBackground : _lightBackground,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: const StadiumBorder(),
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: const StadiumBorder(),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 44),
          shape: const StadiumBorder(),
          textStyle: text.labelLarge,
        ),
      ),
      listTileTheme: ListTileThemeData(
        shape: roundedCard,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: SocioSpace.md,
          vertical: SocioSpace.xs,
        ),
        iconColor: scheme.onSurfaceVariant,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.5),
        space: 1,
        thickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: scheme.inversePrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SocioRadii.control),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        modalBackgroundColor: scheme.surfaceContainerLow,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(SocioRadii.sheet),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SocioRadii.card),
        ),
      ),
      extensions: <ThemeExtension<dynamic>>[
        isDark ? SocioColors.dark : SocioColors.light,
      ],
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: ZoomPageTransitionsBuilder(),
          TargetPlatform.windows: ZoomPageTransitionsBuilder(),
        },
      ),
    );
  }
}
