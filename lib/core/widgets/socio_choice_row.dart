import 'package:material_ui/material_ui.dart';

import '../../app/theme/socio_theme.dart';

/// A single-choice row with an explicit selected state.
///
/// The app uses one selectable-row implementation everywhere instead of mixing
/// radio widgets, so the semantics, tap target and appearance stay identical
/// across platforms and are easy to label for screen readers.
class SocioChoiceRow extends StatelessWidget {
  const SocioChoiceRow({
    super.key,
    required this.selected,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final bool selected;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(SocioRadii.control),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: SocioSpace.xs,
            horizontal: SocioSpace.xxs,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 22,
                color: selected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outline,
              ),
              const SizedBox(width: SocioSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: theme.textTheme.titleSmall),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
