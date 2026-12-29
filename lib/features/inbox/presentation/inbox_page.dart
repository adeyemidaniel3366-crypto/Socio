import 'package:material_ui/material_ui.dart';

import '../../../app/app_controller.dart';
import '../../../app/routing/socio_routes.dart';
import '../../../app/socio_scope.dart';
import '../../../app/theme/socio_theme.dart';
import '../../../core/format/socio_format.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/socio_button.dart';
import '../../../core/widgets/socio_surfaces.dart';
import '../../../domain/domain.dart';

enum _InboxFilter { all, invitations, activity }

extension on _InboxFilter {
  String get label {
    switch (this) {
      case _InboxFilter.all:
        return 'All';
      case _InboxFilter.invitations:
        return 'Invitations';
      case _InboxFilter.activity:
        return 'Activity';
    }
  }

  bool matches(InboxItem item) {
    switch (this) {
      case _InboxFilter.all:
        return true;
      case _InboxFilter.invitations:
        return item.kind == InboxItemKind.invitation;
      case _InboxFilter.activity:
        return item.kind != InboxItemKind.invitation;
    }
  }
}

/// Inbox: invitations, speaking approvals, reminders and safety notices.
class InboxPage extends StatefulWidget {
  const InboxPage({super.key});

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  _InboxFilter _filter = _InboxFilter.all;

  Future<void> _respond(InboxItem item, {required bool accept}) async {
    final AppController app = SocioScope.read(context);
    final InboxItem? updated = await app.respondToInvitation(
      item.id,
      accept: accept,
    );
    if (!mounted) {
      return;
    }
    if (updated == null) {
      showSocioSnack(context, 'We could not update that invitation.', isError: true);
      return;
    }
    showSocioSnack(
      context,
      accept ? 'Invitation accepted.' : 'Invitation declined.',
    );
    final String? sessionId = item.sessionId;
    if (accept && sessionId != null) {
      await SocioRoutes.openSessionDetail(context, sessionId);
    }
  }

  Future<void> _open(InboxItem item) async {
    final AppController app = SocioScope.read(context);
    if (!item.isRead) {
      await app.markInboxRead(item.id);
    }
    final String? sessionId = item.sessionId;
    if (sessionId != null && mounted) {
      await SocioRoutes.openSessionDetail(context, sessionId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppController app = SocioScope.of(context);
    final ThemeData theme = Theme.of(context);
    final DateTime now = app.clock();
    final List<InboxItem> items = app.inbox;
    final List<InboxItem> visible =
        items.where((InboxItem item) => _filter.matches(item)).toList();
    final int unread = app.unreadInboxCount;

    return RefreshIndicator(
      onRefresh: app.refreshInbox,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: <Widget>[
          SocioPageHeader(
            title: 'Inbox',
            subtitle: unread == 0
                ? 'You are all caught up.'
                : '$unread ${unread == 1 ? 'item needs' : 'items need'} a look.',
            trailing: unread == 0
                ? null
                : TextButton(
                    onPressed: () async {
                      for (final InboxItem item in items) {
                        if (!item.isRead) {
                          await app.markInboxRead(item.id);
                        }
                      }
                    },
                    child: const Text('Mark all read'),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: SocioSpace.md),
            child: Wrap(
              spacing: SocioSpace.xs,
              children: <Widget>[
                for (final _InboxFilter filter in _InboxFilter.values)
                  ChoiceChip(
                    label: Text(filter.label),
                    selected: _filter == filter,
                    showCheckmark: false,
                    onSelected: (bool selected) {
                      if (selected) {
                        setState(() {
                          _filter = filter;
                        });
                      }
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: SocioSpace.sm),
          if (visible.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: SocioSpace.xxl),
              child: SocioEmptyView(
                icon: Icons.inbox_rounded,
                title: _filter == _InboxFilter.all
                    ? 'Nothing here yet'
                    : 'Nothing in ${_filter.label.toLowerCase()}',
                message: 'Invitations, speaking approvals and safety updates '
                    'arrive here.',
              ),
            )
          else
            for (final InboxItem item in visible)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  SocioSpace.md,
                  0,
                  SocioSpace.md,
                  SocioSpace.sm,
                ),
                child: _InboxTile(
                  item: item,
                  now: now,
                  onTap: () => _open(item),
                  onAccept: item.isActionable
                      ? () => _respond(item, accept: true)
                      : null,
                  onDecline: item.isActionable
                      ? () => _respond(item, accept: false)
                      : null,
                ),
              ),
          const SizedBox(height: SocioSpace.xxl),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: SocioSpace.md),
            child: Text(
              'Notifications respect your settings. Safety notices are always '
              'delivered.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: SocioSpace.xxl),
        ],
      ),
    );
  }
}

class _InboxTile extends StatelessWidget {
  const _InboxTile({
    required this.item,
    required this.now,
    required this.onTap,
    this.onAccept,
    this.onDecline,
  });

  final InboxItem item;
  final DateTime now;
  final VoidCallback onTap;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final IconData icon = switch (item.kind) {
      InboxItemKind.invitation => Icons.mail_outline_rounded,
      InboxItemKind.speakingApproval => Icons.mic_none_rounded,
      InboxItemKind.reminder => Icons.alarm_rounded,
      InboxItemKind.hostUpdate => Icons.campaign_outlined,
      InboxItemKind.safety => Icons.shield_outlined,
    };

    return SocioCard(
      onTap: onTap,
      color: item.isRead
          ? theme.colorScheme.surfaceContainerLow
          : theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(icon, size: 20, color: theme.colorScheme.primary),
              const SizedBox(width: SocioSpace.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: item.isRead
                            ? FontWeight.w500
                            : FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.body,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (!item.isRead)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(left: SocioSpace.xs, top: 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
          const SizedBox(height: SocioSpace.xs),
          Row(
            children: <Widget>[
              SocioPill(
                label: item.kind.label,
                dense: true,
              ),
              const SizedBox(width: SocioSpace.xs),
              Text(
                relativeTime(item.createdAt, now),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              if (onDecline != null)
                TextButton(
                  onPressed: onDecline,
                  child: const Text('Decline'),
                ),
              if (onAccept != null)
                Padding(
                  padding: const EdgeInsets.only(left: SocioSpace.xxs),
                  child: SocioButton(
                    label: 'Accept',
                    tone: SocioButtonTone.tonal,
                    size: SocioButtonSize.small,
                    onPressed: onAccept,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
