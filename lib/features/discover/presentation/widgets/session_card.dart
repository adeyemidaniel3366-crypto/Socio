import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/socio_theme.dart';
import '../../../../core/format/socio_format.dart';
import '../../../../core/widgets/avatar_bubble.dart';
import '../../../../core/widgets/category_artwork.dart';
import '../../../../core/widgets/live_badge.dart';
import '../../../../core/widgets/socio_surfaces.dart';
import '../../../../domain/domain.dart';

/// The primary discovery card used in the "Live now" rail.
class SessionCard extends StatelessWidget {
  const SessionCard({
    super.key,
    required this.session,
    required this.now,
    required this.onTap,
    this.width = 288,
  });

  final SocioSession session;
  final DateTime now;
  final VoidCallback onTap;
  final double width;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final CategoryArtwork artwork = CategoryArtwork.of(session.category);

    return SizedBox(
      width: width,
      child: SocioCard(
        padding: EdgeInsets.zero,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              height: 108,
              decoration: BoxDecoration(
                gradient: CategoryArtwork.gradientFor(session.category),
              ),
              padding: const EdgeInsets.all(SocioSpace.sm),
              child: Stack(
                children: <Widget>[
                  Align(
                    alignment: Alignment.topRight,
                    child: Icon(
                      artwork.icon,
                      size: 44,
                      color: Colors.white.withValues(alpha: 0.35),
                    ),
                  ),
                  Align(
                    alignment: Alignment.topLeft,
                    child: session.isLive
                        ? const LiveBadge()
                        : SocioPill(
                            label: session.startLabel(now),
                            icon: Icons.schedule_rounded,
                            background: Colors.black.withValues(alpha: 0.35),
                            foreground: Colors.white,
                            dense: true,
                          ),
                  ),
                  Align(
                    alignment: Alignment.bottomLeft,
                    child: SocioPill(
                      label: session.kind.label,
                      icon: session.kind == SessionKind.interactiveShow
                          ? Icons.auto_awesome_rounded
                          : Icons.graphic_eq_rounded,
                      background: Colors.black.withValues(alpha: 0.35),
                      foreground: Colors.white,
                      dense: true,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(SocioSpace.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    session.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: SocioSpace.xxs),
                  Text(
                    session.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: SocioSpace.sm),
                  Row(
                    children: <Widget>[
                      ProfileAvatar(user: session.host, size: 26),
                      const SizedBox(width: SocioSpace.xs),
                      Expanded(
                        child: Text(
                          session.host.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium,
                        ),
                      ),
                      if (session.audienceCount > 0)
                        Row(
                          children: <Widget>[
                            Icon(
                              Icons.headphones_rounded,
                              size: 14,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              compactCount(session.audienceCount),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact row used in the "Upcoming" list.
class SessionListTile extends StatelessWidget {
  const SessionListTile({
    super.key,
    required this.session,
    required this.now,
    required this.onTap,
  });

  final SocioSession session;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final CategoryArtwork artwork = CategoryArtwork.of(session.category);

    return SocioCard(
      onTap: onTap,
      padding: const EdgeInsets.all(SocioSpace.sm),
      child: Row(
        children: <Widget>[
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: CategoryArtwork.gradientFor(session.category),
              borderRadius: BorderRadius.circular(SocioRadii.control),
            ),
            child: Icon(artwork.icon, color: Colors.white),
          ),
          const SizedBox(width: SocioSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  session.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  '${session.startLabel(now)} · ${session.host.displayName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (session.visibility != SessionVisibility.public)
            SocioPill(
              label: session.visibility.label,
              icon: Icons.lock_outline_rounded,
              dense: true,
            )
          else
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
        ],
      ),
    );
  }
}
