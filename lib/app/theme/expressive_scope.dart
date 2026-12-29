import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

/// Gives `material_3_expressive` components the app's design tokens.
///
/// The package reads an inherited `M3EThemeData`; deriving it from the current
/// Material [ThemeData] keeps one source of truth for colour, typography and
/// density. This mirrors how production apps in this SDK generation bridge the
/// two libraries without replacing their Material theme.
class ExpressiveScope extends StatelessWidget {
  const ExpressiveScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return M3EInheritedTheme(
      data: M3EThemeData.fromMaterial(Theme.of(context)),
      child: child,
    );
  }
}
