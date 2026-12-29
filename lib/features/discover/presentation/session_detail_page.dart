import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_controller.dart';
import '../../../app/routing/socio_routes.dart';
import '../../../app/socio_scope.dart';
import '../../../app/theme/socio_theme.dart';
import '../../../core/format/socio_format.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/avatar_bubble.dart';
import '../../../core/widgets/category_artwork.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/live_badge.dart';
import '../../../core/widgets/socio_button.dart';
import '../../../core/widgets/socio_surfaces.dart';
import '../../../domain/domain.dart';
import '../../safety/presentation/report_sheet.dart';

/// The pre-join screen: topic, host, rules and participation expectations.
class SessionDetailPage extends StatefulWidget {
  const SessionDetailPage({super.key, required this.sessionId});

  final String sessionId;

  @override
  State<SessionDetailPage> createState() => _SessionDetailPageState();
}

class _SessionDetailPageState extends State<SessionDetailPage> {
  AsyncValue<SocioSession> _session =
      const AsyncValue<SocioSession>.loading();
  bool _initialised = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialised) {
      _initialised = true;
      _load();
    }
  }

  Future<void> _load() async {
    final AppController app = SocioScope.read(context);
    setState(() {
      _session = const AsyncValue<SocioSession>.loading();
    });
    final SocioSession? cached = app.sessionById(widget.sessionId);
    if (cached != null) {
      setState(() {
        _session = AsyncValue<SocioSession>.data(cached);
        _initialised = true;
      });
    }
    try {
      final SocioSession? fetched =
          await app.repository.sessionById(widget.sessionId);
      if (!mounted) {
        return;
      }
      setState(() {
        _session = fetched == null
            ? const AsyncValue<SocioSession>.error(
                'This session is no longer available.',
              )
            : AsyncValue<SocioSession>.data(fetched);
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      if (!_session.hasValue) {
        setState(() {
          _session = AsyncValue<SocioSession>.error(error);
        });
      }
    }
  }

  Future<void> _openSession(SocioSession session) async {
    final Future<void> Function() open = switch (session.kind) {
      SessionKind.privateCall => () => SocioRoutes.openCall(context, session.id),
      SessionKind.interactiveShow => () =>
          SocioRoutes.openShow(context, session.id),
      SessionKind.liveRoom => () =>
          SocioRoutes.openLiveRoom(context, session.id),
    };
    await open();
  }

  void _setReminder(SocioSession session) {
    showSocioSnack(
      context,
      'Reminder set for ${session.title}. We will nudge you 10 minutes before.',
    );
  }

  Future<void> _copyInviteLink(SocioSession session) async {
    await Clipboard.setData(
      ClipboardData(text: 'https://socio.app/s/${session.id}'),
    );
    if (!mounted) {
      return;
    }
    showSocioSnack(
      context,
      session.visibility == SessionVisibility.public
          ? 'Public link copied. Anyone with it can listen.'
          : 'Invite link copied. Only the people you send it to can join.',
    );
  }

  Future<void> _blockHost(SocioSession session) async {
    final AppController app = SocioScope.read(context);
    final bool confirmed = await showSocioConfirm(
      context,
      title: 'Block ${session.host.displayName}?',
      message: 'They will not be able to invite you or call you, and their '
          'sessions stop appearing in your Discover feed.',
      confirmLabel: 'Block',
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }
    await app.blockUser(session.host, note: 'Blocked from ${session.title}');
    if (!mounted) {
      return;
    }
    showSocioSnack(context, '${session.host.displayName} is blocked.');
  }

  Future<void> _reportHost(SocioSession session) async {
    await showReportSheet(
      context,
      reportedUser: session.host,
      sessionId: session.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _session.when(
        onLoading: () => const Center(child: SocioLoading()),
        onError: (Object error) => Center(
          child: SocioErrorView(
            message: error is String ? error : 'This session is unavailable.',
            onRetry: _load,
          ),
        ),
        onData: (SocioSession session) => _SessionDetailBody(
          session: session,
          now: SocioScope.of(context).clock(),
          onJoin: () => _openSession(session),
          onRemind: () => _setReminder(session),
          onCopyLink: () => _copyInviteLink(session),
          onBlock: () => _blockHost(session),
          onReport: () => _reportHost(session),
        ),
      ),
    );
  }
}

class _SessionDetailBody extends StatelessWidget {
  const _SessionDetailBody({
    required this.session,
    required this.now,
    required this.onJoin,
    required this.onRemind,
    required this.onCopyLink,
    required this.onBlock,
    required this.onReport,
  });

  final SocioSession session;
  final DateTime now;
  final VoidCallback onJoin;
  final VoidCallback onRemind;
  final VoidCallback onCopyLink;
  final VoidCallback onBlock;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final CategoryArtwork artwork = CategoryArtwork.of(session.category);

    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar(
          pinned: true,
          expandedHeight: 236,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          actions: <Widget>[
            PopupMenuButton<String>(
              tooltip: 'Session options',
              onSelected: (String value) {
                switch (value) {
                  case 'copy':
                    onCopyLink();
                    break;
                  case 'report':
                    onReport();
                    break;
                  case 'block':
                    onBlock();
                    break;
                }
              },
              itemBuilder: (BuildContext context) =>
                  <PopupMenuEntry<String>>[
                const PopupMenuItem<String>(
                  value: 'copy',
                  child: Text('Copy invite link'),
                ),
                const PopupMenuItem<String>(
                  value: 'report',
                  child: Text('Report a problem'),
                ),
                PopupMenuItem<String>(
                  value: 'block',
                  child: Text('Block ${session.host.firstName}'),
                ),
              ],
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: BoxDecoration(
                gradient: CategoryArtwork.gradientFor(session.category),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  SocioSpace.md,
                  SocioSpace.xxl,
                  SocioSpace.md,
                  SocioSpace.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        if (session.isLive)
                          const LiveBadge()
                        else
                          SocioPill(
                            label: session.startLabel(now),
                            icon: Icons.schedule_rounded,
                            background: Colors.black.withValues(alpha: 0.35),
                            foreground: Colors.white,
                            dense: true,
                          ),
                        const SizedBox(width: SocioSpace.xs),
                        SocioPill(
                          label: session.kind.label,
                          icon: Icons.auto_awesome_rounded,
                          background: Colors.black.withValues(alpha: 0.35),
                          foreground: Colors.white,
                          dense: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: SocioSpace.sm),
                    Text(
                      session.title,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: SocioSpace.xxs),
                    Text(
                      session.category.label,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              SocioSpace.md,
              SocioSpace.md,
              SocioSpace.md,
              SocioSpace.xxl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _HostRow(session: session),
                const SizedBox(height: SocioSpace.md),
                Text(
                  session.summary,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: SocioSpace.md),
                Wrap(
                  spacing: SocioSpace.xs,
                  runSpacing: SocioSpace.xs,
                  children: <Widget>[
                    SocioPill(
                      label: session.visibility.label,
                      icon: session.visibility == SessionVisibility.public
                          ? Icons.public_rounded
                          : Icons.lock_outline_rounded,
                    ),
                    SocioPill(
                      label: '${session.durationMinutes} min',
                      icon: Icons.timer_outlined,
                    ),
                    if (session.audienceCount > 0)
                      SocioPill(
                        label: '${compactCount(session.audienceCount)} listening',
                        icon: Icons.headphones_rounded,
                      ),
                    if (session.audioOnly)
                      const SocioPill(
                        label: 'Audio only',
                        icon: Icons.mic_none_rounded,
                      ),
                  ],
                ),
                const SizedBox(height: SocioSpace.md),
                SocioCard(
                  color: theme.colorScheme.surfaceContainer,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(
                        Icons.info_outline_rounded,
                        size: 20,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: SocioSpace.xs),
                      Expanded(
                        child: Text(
                          session.visibility.explanation,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (session.showFormat != null) ...<Widget>[
                  const SizedBox(height: SocioSpace.lg),
                  Text('How this show works', style: theme.textTheme.titleMedium),
                  const SizedBox(height: SocioSpace.xs),
                  Text(
                    session.showFormat!.label,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    session.showFormat!.description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (session.roundCount > 0) ...<Widget>[
                    const SizedBox(height: SocioSpace.xs),
                    SocioPill(
                      label: '${session.roundCount} rounds',
                      icon: Icons.format_list_numbered_rounded,
                      dense: true,
                    ),
                  ],
                ],
                const SizedBox(height: SocioSpace.lg),
                Text('Before you join', style: theme.textTheme.titleMedium),
                const SizedBox(height: SocioSpace.xs),
                if (session.rules.isEmpty)
                  Text(
                    'The host has not added extra rules. Community standards '
                    'still apply.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  )
                else
                  Column(
                    children: <Widget>[
                      for (final String rule in session.rules)
                        Padding(
                          padding:
                              const EdgeInsets.only(bottom: SocioSpace.xs),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Icon(
                                Icons.check_circle_outline_rounded,
                                size: 18,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: SocioSpace.xs),
                              Expanded(
                                child: Text(
                                  rule,
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                const SizedBox(height: SocioSpace.lg),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: TextButton.icon(
                        onPressed: onReport,
                        icon: const Icon(Icons.flag_outlined),
                        label: const Text('Report'),
                      ),
                    ),
                    Expanded(
                      child: TextButton.icon(
                        onPressed: onBlock,
                        icon: const Icon(Icons.block_rounded),
                        label: const Text('Block host'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HostRow extends StatelessWidget {
  const _HostRow({required this.session});

  final SocioSession session;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      children: <Widget>[
        ProfileAvatar(user: session.host, size: 52),
        const SizedBox(width: SocioSpace.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Flexible(
                    child: Text(
                      session.host.displayName,
                      style: theme.textTheme.titleMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (session.host.isVerified)
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Icon(
                        Icons.verified_rounded,
                        size: 16,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                ],
              ),
              Text(
                'Host · ${compactCount(session.host.followerCount)} followers',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (session.coHosts.isNotEmpty)
          SocioPill(
            label: '+${session.coHosts.length} co-host'
                '${session.coHosts.length == 1 ? '' : 's'}',
            dense: true,
          ),
      ],
    );
  }
}
