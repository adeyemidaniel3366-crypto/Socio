import 'package:material_ui/material_ui.dart';

import '../../../app/theme/socio_theme.dart';
import '../../../core/widgets/socio_surfaces.dart';

/// Community standards, written for people, not lawyers.
class CommunityStandardsPage extends StatelessWidget {
  const CommunityStandardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Community standards')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          SocioSpace.md,
          SocioSpace.sm,
          SocioSpace.md,
          SocioSpace.xxl,
        ),
        children: <Widget>[
          Text(
            'Socio exists so people can take part in conversations, not watch '
            'from the edges. That only works if every room is safe to walk '
            'into.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const _StandardsSection(
            title: 'How we treat each other',
            body: 'Disagree with ideas, never with people. Assume someone in '
                'the room is having a hard day. Give people room to finish a '
                'thought, and let the host run the queue.',
          ),
          const _StandardsSection(
            title: 'What is not allowed',
            body: '• Harassment, threats or targeted insults\n'
                '• Hate speech or attacks based on identity\n'
                '• Sexual content involving minors, or any sexual content in '
                'rooms marked for general audiences\n'
                '• Sharing someone else’s private information\n'
                '• Impersonating another person or organisation\n'
                '• Scams, phishing, or asking people for money or credentials\n'
                '• Recording a session without telling everyone in it',
          ),
          const _StandardsSection(
            title: 'How rooms stay safe',
            body: 'Hosts approve every audience member who asks to speak. '
                'Hosts and moderators can mute, remove and end a session. '
                'Anyone can report a person or a room, and block someone so '
                'they cannot contact them again.',
          ),
          const _StandardsSection(
            title: 'What happens after a report',
            body: 'The safety team reviews the report against these standards. '
                'Depending on what happened, we may remove content, warn an '
                'account, restrict features, or suspend access. Significant '
                'account actions can be appealed from the email we send.',
          ),
          const _StandardsSection(
            title: 'When someone is at risk',
            body: 'If someone describes immediate danger, contact local '
                'emergency services first, then report it in Socio so we can '
                'escalate quickly.',
          ),
          const _StandardsSection(
            title: 'Age guidance',
            body: 'Socio is intended for people aged 18 and over. Live rooms '
                'with unmoderated access to strangers are not appropriate for '
                'younger audiences, and host approval exists partly to keep '
                'those rooms accountable.',
          ),
          const SizedBox(height: SocioSpace.md),
          SocioCard(
            color: theme.colorScheme.surfaceContainer,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.mail_outline_rounded,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: SocioSpace.sm),
                Expanded(
                  child: Text(
                    'This prototype describes the standards a production '
                    'release would enforce. Reporting, moderation review and '
                    'appeals still need real services behind them.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StandardsSection extends StatelessWidget {
  const _StandardsSection({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: SocioSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.titleMedium),
          ),
          const SizedBox(height: SocioSpace.xs),
          Text(
            body,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }
}
