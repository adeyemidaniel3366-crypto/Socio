import 'package:material_ui/material_ui.dart';

import '../../app/routing/socio_routes.dart';
import '../../app/socio_scope.dart';
import '../../app/theme/socio_theme.dart';
import 'avatar_bubble.dart';

/// The title block used at the top of each primary tab.
class SocioPageHeader extends StatelessWidget {
  const SocioPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SocioSpace.md,
        SocioSpace.md,
        SocioSpace.md,
        SocioSpace.xs,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(title, style: theme.textTheme.headlineSmall),
                ),
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing! else const ProfileButton(),
        ],
      ),
    );
  }
}

/// Avatar shortcut to the profile and settings area.
class ProfileButton extends StatelessWidget {
  const ProfileButton({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    final currentUser = SocioScope.of(context).currentUser;
    return Tooltip(
      message: 'Your profile and settings',
      child: InkWell(
        borderRadius: BorderRadius.circular(size),
        onTap: () => SocioRoutes.openProfile(context),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: ProfileAvatar(user: currentUser, size: size),
        ),
      ),
    );
  }
}
