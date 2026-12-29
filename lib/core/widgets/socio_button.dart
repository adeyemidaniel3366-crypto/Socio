import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

/// Visual weight of a [SocioButton].
enum SocioButtonTone { filled, tonal, outlined, text, elevated }

/// How much room a [SocioButton] takes up.
///
/// Two steps is deliberate: primary actions are comfortable to tap, secondary
/// ones stay compact, and neither leaks the expressive package's size tokens
/// into feature code.
enum SocioButtonSize { small, medium }

/// The app's primary action button, built on the Material 3 Expressive button.
///
/// Wrapping the package keeps its usage in one place: if the expressive API
/// changes, only this file needs to move, and foreground colours stay legible
/// because they are resolved from the theme here rather than left to chance.
class SocioButton extends StatelessWidget {
  const SocioButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.tone = SocioButtonTone.filled,
    this.size = SocioButtonSize.small,
    this.expand = false,
  });

  final String label;

  /// Null renders the button disabled, exactly like Material buttons.
  final VoidCallback? onPressed;
  final IconData? icon;
  final SocioButtonTone tone;
  final SocioButtonSize size;

  /// Stretch to the width of the parent.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool enabled = onPressed != null;

    final Color foreground = switch (tone) {
      SocioButtonTone.filled => scheme.onPrimary,
      SocioButtonTone.tonal => scheme.onSecondaryContainer,
      SocioButtonTone.outlined => scheme.primary,
      SocioButtonTone.text => scheme.primary,
      SocioButtonTone.elevated => scheme.primary,
    };
    final Color resolved =
        enabled ? foreground : scheme.onSurface.withValues(alpha: 0.38);
    final M3EButtonSize resolvedSize = switch (size) {
      SocioButtonSize.small => M3EButtonSize.sm,
      SocioButtonSize.medium => M3EButtonSize.md,
    };
    final M3EButtonStyle style = switch (tone) {
      SocioButtonTone.filled => M3EButtonStyle.filled,
      SocioButtonTone.tonal => M3EButtonStyle.tonal,
      SocioButtonTone.outlined => M3EButtonStyle.outlined,
      SocioButtonTone.text => M3EButtonStyle.text,
      SocioButtonTone.elevated => M3EButtonStyle.elevated,
    };

    final Widget button = M3EButton(
      onPressed: onPressed,
      enabled: enabled,
      style: style,
      size: resolvedSize,
      label: Text(
        label,
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.labelLarge?.copyWith(color: resolved),
      ),
      icon: icon == null ? null : Icon(icon, size: 20, color: resolved),
      semanticLabel: label,
    );

    if (!expand) {
      return button;
    }
    return SizedBox(width: double.infinity, child: button);
  }
}
