import 'package:material_ui/material_ui.dart';

/// Motion tokens for Socio.
///
/// Expressive motion is welcome in Socio, but it must never get in the way of
/// an important control: when the platform (or the in-app accessibility
/// setting) asks for reduced motion, animations collapse to near-instant
/// state changes.
abstract final class SocioMotion {
  static const Duration quick = Duration(milliseconds: 140);
  static const Duration standard = Duration(milliseconds: 240);
  static const Duration deliberate = Duration(milliseconds: 420);

  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
  static const Curve emphasis = Curves.easeOutBack;

  /// True when animations should be avoided.
  static bool reduceMotion(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// Collapses [duration] when reduced motion is requested.
  static Duration resolve(BuildContext context, Duration duration) =>
      reduceMotion(context) ? const Duration(milliseconds: 1) : duration;

  /// Standard curve for [AnimatedContainer] style transitions.
  static Curve curve(BuildContext context) =>
      reduceMotion(context) ? Curves.linear : enter;
}
