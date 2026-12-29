import 'package:material_ui/material_ui.dart';

import '../../../app/app_controller.dart';
import '../../../app/routing/socio_routes.dart';
import '../../../app/socio_scope.dart';
import '../../../app/theme/socio_theme.dart';
import '../../../core/format/socio_format.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/socio_surfaces.dart';
import '../../../domain/domain.dart';

/// Account, privacy, notification, accessibility and safety controls.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppController app = SocioScope.of(context);
    final AppSettings settings = app.settings;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          SocioSpace.md,
          0,
          SocioSpace.md,
          SocioSpace.xxl,
        ),
        children: <Widget>[
          SocioListSection(
            title: 'Appearance',
            description: 'Socio follows your system theme unless you choose '
                'otherwise.',
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(SocioSpace.sm),
                child: Wrap(
                  spacing: SocioSpace.xs,
                  children: <Widget>[
                    for (final ThemePreference preference
                        in ThemePreference.values)
                      ChoiceChip(
                        label: Text(preference.label),
                        selected: settings.themePreference == preference,
                        showCheckmark: false,
                        onSelected: (bool selected) {
                          if (selected) {
                            app.setThemePreference(preference);
                          }
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
          SocioListSection(
            title: 'Privacy',
            description: settings.privacy.profileVisibility.explanation,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(SocioSpace.sm),
                child: Wrap(
                  spacing: SocioSpace.xs,
                  children: <Widget>[
                    for (final ProfileVisibility visibility
                        in ProfileVisibility.values)
                      ChoiceChip(
                        label: Text(visibility.label),
                        selected:
                            settings.privacy.profileVisibility == visibility,
                        showCheckmark: false,
                        onSelected: (bool selected) {
                          if (selected) {
                            app.updatePrivacy(
                              settings.privacy.copyWith(
                                profileVisibility: visibility,
                              ),
                            );
                          }
                        },
                      ),
                  ],
                ),
              ),
              SwitchListTile.adaptive(
                value: settings.privacy.allowInvites,
                onChanged: (bool value) => app.updatePrivacy(
                  settings.privacy.copyWith(allowInvites: value),
                ),
                title: const Text('Allow invitations'),
                subtitle: const Text(
                  'People can invite you to rooms and private calls.',
                ),
              ),
              SwitchListTile.adaptive(
                value: settings.privacy.allowSpeakingRequests,
                onChanged: (bool value) => app.updatePrivacy(
                  settings.privacy.copyWith(allowSpeakingRequests: value),
                ),
                title: const Text('Allow speaking requests'),
                subtitle: const Text(
                  'People you meet in rooms can ask you to speak.',
                ),
              ),
              SwitchListTile.adaptive(
                value: settings.privacy.showActivityStatus,
                onChanged: (bool value) => app.updatePrivacy(
                  settings.privacy.copyWith(showActivityStatus: value),
                ),
                title: const Text('Show when I am in a room'),
                subtitle: const Text(
                  'Friends can see which public rooms you have joined.',
                ),
              ),
              SwitchListTile.adaptive(
                value: settings.privacy.appearInDiscovery,
                onChanged: (bool value) => app.updatePrivacy(
                  settings.privacy.copyWith(appearInDiscovery: value),
                ),
                title: const Text('Appear in Discover search'),
                subtitle: const Text(
                  'Turn this off to keep your profile out of search results.',
                ),
              ),
            ],
          ),
          SocioListSection(
            title: 'Notifications',
            description: 'Safety notices are always delivered, whatever you '
                'choose here.',
            children: <Widget>[
              SwitchListTile.adaptive(
                value: settings.notifications.invites,
                onChanged: (bool value) => app.updateNotifications(
                  settings.notifications.copyWith(invites: value),
                ),
                title: const Text('Invitations'),
                subtitle: const Text('When someone invites you to a session.'),
              ),
              SwitchListTile.adaptive(
                value: settings.notifications.sessionReminders,
                onChanged: (bool value) => app.updateNotifications(
                  settings.notifications.copyWith(sessionReminders: value),
                ),
                title: const Text('Session reminders'),
                subtitle: const Text('Ten minutes before a session you saved.'),
              ),
              SwitchListTile.adaptive(
                value: settings.notifications.speakingApprovals,
                onChanged: (bool value) => app.updateNotifications(
                  settings.notifications.copyWith(speakingApprovals: value),
                ),
                title: const Text('Speaking approvals'),
                subtitle: const Text(
                  'When a host approves or declines your request to speak.',
                ),
              ),
            ],
          ),
          SocioListSection(
            title: 'Accessibility',
            children: <Widget>[
              SwitchListTile.adaptive(
                value: settings.accessibility.captionsEnabled,
                onChanged: (bool value) => app.updateAccessibility(
                  settings.accessibility.copyWith(captionsEnabled: value),
                ),
                title: const Text('Captions in live sessions'),
                subtitle: const Text(
                  'Prefer live captions when a session provides them.',
                ),
              ),
              SwitchListTile.adaptive(
                value: settings.accessibility.reduceMotion,
                onChanged: (bool value) => app.updateAccessibility(
                  settings.accessibility.copyWith(reduceMotion: value),
                ),
                title: const Text('Reduce motion'),
                subtitle: const Text(
                  'Replaces springy transitions with short fades.',
                ),
              ),
              SwitchListTile.adaptive(
                value: settings.accessibility.largerText,
                onChanged: (bool value) => app.updateAccessibility(
                  settings.accessibility.copyWith(largerText: value),
                ),
                title: const Text('Larger text'),
                subtitle: const Text(
                  'Adds one step on top of your system text size.',
                ),
              ),
              SwitchListTile.adaptive(
                value: settings.accessibility.highContrast,
                onChanged: (bool value) => app.updateAccessibility(
                  settings.accessibility.copyWith(highContrast: value),
                ),
                title: const Text('Higher contrast'),
                subtitle: const Text('Strengthens outlines and surface edges.'),
              ),
            ],
          ),
          SocioListSection(
            title: 'Safety and support',
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.block_rounded),
                title: const Text('Blocked accounts'),
                subtitle: Text(
                  app.blockedAccounts.isEmpty
                      ? 'Nobody is blocked'
                      : personCount(app.blockedAccounts.length),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => SocioRoutes.openBlockedAccounts(context),
              ),
              ListTile(
                leading: const Icon(Icons.gavel_rounded),
                title: const Text('Community standards'),
                subtitle: const Text('What is allowed, and what happens after '
                    'a report'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => SocioRoutes.openCommunityStandards(context),
              ),
              ListTile(
                leading: const Icon(Icons.history_rounded),
                title: const Text('Your reports'),
                subtitle: Text(
                  app.reportHistory.isEmpty
                      ? 'You have not reported anyone'
                      : '${app.reportHistory.length} submitted',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _showReportHistory(context, app),
              ),
            ],
          ),
          SocioListSection(
            title: 'Account',
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.logout_rounded),
                title: const Text('Sign out'),
                onTap: () async {
                  final bool confirmed = await showSocioConfirm(
                    context,
                    title: 'Sign out of Socio?',
                    message: 'This prototype keeps everything in memory, so '
                        'signing out only resets the demo.',
                    confirmLabel: 'Sign out',
                  );
                  if (!confirmed || !context.mounted) {
                    return;
                  }
                  showSocioSnack(
                    context,
                    'Accounts arrive with the backend. Nothing was signed out.',
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: SocioSpace.md),
          Text(
            'Socio prototype · 0.1.0 · No production backend is connected.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Future<void> _showReportHistory(BuildContext context, AppController app) {
    final List<ReportReceipt> reports = app.reportHistory;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        final ThemeData theme = Theme.of(sheetContext);
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            SocioSpace.md,
            0,
            SocioSpace.md,
            SocioSpace.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Your reports', style: theme.textTheme.titleLarge),
              const SizedBox(height: SocioSpace.xxs),
              Text(
                'Only you and the safety team can see these.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: SocioSpace.md),
              if (reports.isEmpty)
                Text(
                  'You have not reported anyone.',
                  style: theme.textTheme.bodyMedium,
                )
              else
                for (final ReportReceipt receipt in reports)
                  Padding(
                    padding: const EdgeInsets.only(bottom: SocioSpace.xs),
                    child: SocioCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            receipt.category.label,
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${receipt.reportedUserName} · reference '
                            '${receipt.reference}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            relativeTime(receipt.submittedAt, app.clock()),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}
