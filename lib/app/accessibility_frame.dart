import 'package:material_ui/material_ui.dart';

import '../domain/domain.dart';

/// Applies the in-app accessibility settings on top of the platform ones.
///
/// The user's OS-level preferences always win: Socio only adds larger text,
/// reduced motion or higher contrast when the user asked for it inside the app.
class AccessibilityFrame extends StatelessWidget {
  const AccessibilityFrame({
    super.key,
    required this.settings,
    required this.child,
  });

  final AppSettings settings;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final MediaQueryData media = MediaQuery.of(context);
    final double currentScale = media.textScaler.scale(14) / 14;
    final TextScaler scaler = settings.accessibility.largerText
        ? TextScaler.linear((currentScale * 1.15).clamp(1.0, 2.4).toDouble())
        : media.textScaler;

    return MediaQuery(
      data: media.copyWith(
        textScaler: scaler,
        disableAnimations:
            settings.accessibility.reduceMotion || media.disableAnimations,
        highContrast:
            settings.accessibility.highContrast || media.highContrast,
      ),
      child: child,
    );
  }
}
