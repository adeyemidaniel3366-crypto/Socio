import 'package:material_ui/material_ui.dart';

import '../../../app/app_controller.dart';
import '../../../app/socio_scope.dart';
import '../../../app/theme/socio_theme.dart';
import '../../../core/format/socio_format.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/avatar_bubble.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/socio_surfaces.dart';
import '../../../domain/domain.dart';

/// Lists blocked accounts with a one-tap way back.
class BlockedAccountsPage extends StatelessWidget {
  const BlockedAccountsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppController app = SocioScope.of(context);
    final List<BlockedAccount> blocked = app.blockedAccounts;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Blocked accounts')),
      body: blocked.isEmpty
          ? const SocioEmptyView(
              icon: Icons.block_rounded,
              title: 'Nobody is blocked',
              message: 'When you block someone, they appear here so you can '
                  'always undo it.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                SocioSpace.md,
                SocioSpace.sm,
                SocioSpace.md,
                SocioSpace.xxl,
              ),
              children: <Widget>[
                Text(
                  'Blocked people cannot invite you, call you, or see your '
                  'activity. Their sessions stop appearing in Discover.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: SocioSpace.md),
                for (final BlockedAccount account in blocked)
                  Padding(
                    padding: const EdgeInsets.only(bottom: SocioSpace.sm),
                    child: SocioCard(
                      child: Row(
                        children: <Widget>[
                          AvatarBubble(name: account.displayName, size: 44),
                          const SizedBox(width: SocioSpace.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  account.displayName,
                                  style: theme.textTheme.titleSmall,
                                ),
                                Text(
                                  '@${account.handle} · blocked '
                                  '${relativeTime(account.blockedAt, app.clock())}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                if (account.note.isNotEmpty)
                                  Text(
                                    account.note,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontStyle: FontStyle.italic,
                                      color:
                                          theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              await app.unblockUser(account.userId);
                              if (!context.mounted) {
                                return;
                              }
                              showSocioSnack(
                                context,
                                '${account.displayName} is unblocked.',
                              );
                            },
                            child: const Text('Unblock'),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
