import 'package:material_ui/material_ui.dart';

import '../../../app/app_controller.dart';
import '../../../app/routing/socio_routes.dart';
import '../../../app/socio_scope.dart';
import '../../../app/theme/socio_theme.dart';
import '../../../core/format/socio_format.dart';
import '../../../core/widgets/avatar_bubble.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/socio_button.dart';
import '../../../core/widgets/socio_surfaces.dart';
import '../../../domain/domain.dart';

/// Profile: identity, hosted sessions, safety shortcuts and settings.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppController app = SocioScope.of(context);
    final UserProfile user = app.currentUser;
    final ThemeData theme = Theme.of(context);
    final List<SocioSession> hosted = app.sessions
        .where((SocioSession session) => session.host.id == user.id)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Settings',
            onPressed: () => SocioRoutes.openSettings(context),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          SocioSpace.md,
          0,
          SocioSpace.md,
          SocioSpace.xxl,
        ),
        children: <Widget>[
          Center(child: ProfileAvatar(user: user, size: 88)),
          const SizedBox(height: SocioSpace.sm),
          Center(
            child: Text(user.displayName, style: theme.textTheme.headlineSmall),
          ),
          Center(
            child: Text(
              '@${user.handle}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: SocioSpace.sm),
          Text(
            user.bio,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: SocioSpace.sm),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: SocioSpace.xs,
            runSpacing: SocioSpace.xs,
            children: <Widget>[
              for (final String topic in user.topics)
                SocioPill(label: topic, icon: Icons.tag_rounded, dense: true),
            ],
          ),
          const SizedBox(height: SocioSpace.md),
          SocioCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                _Stat(
                  label: 'Followers',
                  value: compactCount(user.followerCount),
                ),
                _Stat(
                  label: 'Hosted',
                  value: '${user.hostedSessions}',
                ),
                _Stat(
                  label: 'Blocked',
                  value: '${app.blockedAccounts.length}',
                ),
              ],
            ),
          ),
          const SizedBox(height: SocioSpace.md),
          Row(
            children: <Widget>[
              Expanded(
                child: SocioButton(
                  label: 'Settings',
                  icon: Icons.settings_outlined,
                  tone: SocioButtonTone.tonal,
                  expand: true,
                  onPressed: () => SocioRoutes.openSettings(context),
                ),
              ),
              const SizedBox(width: SocioSpace.xs),
              Expanded(
                child: SocioButton(
                  label: 'Safety centre',
                  icon: Icons.shield_outlined,
                  tone: SocioButtonTone.outlined,
                  expand: true,
                  onPressed: () => SocioRoutes.openCommunityStandards(context),
                ),
              ),
            ],
          ),
          const SocioSectionHeader(
            title: 'Sessions you host',
            subtitle: 'Only you can start or end these',
          ),
          if (hosted.isEmpty)
            SocioCard(
              child: Text(
                'You are not hosting anything yet. Start a room from the '
                'Create tab and it will appear here.',
                style: theme.textTheme.bodyMedium,
              ),
            )
          else
            for (final SocioSession session in hosted)
              Padding(
                padding: const EdgeInsets.only(bottom: SocioSpace.sm),
                child: SocioCard(
                  onTap: () => session.isLive
                      ? (session.kind == SessionKind.interactiveShow
                          ? SocioRoutes.openShow(context, session.id)
                          : SocioRoutes.openLiveRoom(context, session.id))
                      : SocioRoutes.openSessionDetail(context, session.id),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        session.isLive
                            ? Icons.graphic_eq_rounded
                            : Icons.event_outlined,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: SocioSpace.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              session.title,
                              style: theme.textTheme.titleSmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              session.isLive
                                  ? 'Live · ${compactCount(session.audienceCount)} listening'
                                  : session.startLabel(app.clock()),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              ),
          const SocioSectionHeader(
            title: 'Account and safety',
            subtitle: 'Everything about how you show up in Socio',
          ),
          SocioCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.lock_outline_rounded),
                  title: const Text('Privacy'),
                  subtitle: Text(app.settings.privacy.profileVisibility.label),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => SocioRoutes.openSettings(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.accessibility_new_rounded),
                  title: const Text('Accessibility'),
                  subtitle: Text(
                    '${app.settings.accessibility.captionsEnabled ? 'Captions on' : 'Captions off'}'
                    ' · ${app.settings.accessibility.reduceMotion ? 'Reduced motion' : 'Standard motion'}',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => SocioRoutes.openSettings(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.block_rounded),
                  title: const Text('Blocked accounts'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => SocioRoutes.openBlockedAccounts(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.flag_outlined),
                  title: const Text('Report something'),
                  subtitle: const Text('From inside any room, or from a profile'),
                  onTap: () => showSocioMessage(
                    context,
                    title: 'Reporting from a room',
                    message: 'Open any session and use the menu in the top bar '
                        'to report a person or a room. Every report gives you a '
                        'reference number.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: SocioSpace.md),
          Text(
            'Signed in as ${user.displayName} · prototype data only',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      children: <Widget>[
        Text(value, style: theme.textTheme.titleLarge),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
