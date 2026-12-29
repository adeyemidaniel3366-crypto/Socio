import 'package:material_ui/material_ui.dart';

import '../../../app/app_controller.dart';
import '../../../app/session_controller.dart';
import '../../../app/socio_scope.dart';
import '../../../app/theme/socio_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/avatar_bubble.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/live_badge.dart';
import '../../../core/widgets/socio_button.dart';
import '../../../core/widgets/socio_surfaces.dart';
import '../../../domain/domain.dart';
import '../../live_rooms/presentation/widgets/room_chat_sheet.dart';
import '../../safety/presentation/report_sheet.dart';
import 'widgets/round_view.dart';

/// An interactive show: one round at a time, with host-controlled reveals.
class ShowPage extends StatefulWidget {
  const ShowPage({super.key, required this.sessionId});

  final String sessionId;

  @override
  State<ShowPage> createState() => _ShowPageState();
}

class _ShowPageState extends State<ShowPage> {
  SessionController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller == null) {
      _controller = SessionController(
        repository: SocioScope.read(context).repository,
        sessionId: widget.sessionId,
      );
      _controller!.load();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  SessionController get _session => _controller!;

  Future<void> _report(String? error) async {
    if (error == null || !mounted) {
      return;
    }
    showSocioSnack(context, error, isError: true);
  }

  Future<void> _openChat() async {
    final DateTime now = SocioScope.read(context).clock();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: RoomChatSheet(controller: _session, now: now),
      ),
    );
  }

  Future<void> _leave() async {
    final SessionRoomState? room = _session.room;
    if (room == null) {
      Navigator.of(context).maybePop();
      return;
    }
    if (room.isHost) {
      await _endShow(room);
      return;
    }
    final bool leave = await showSocioConfirm(
      context,
      title: 'Leave this show?',
      message: 'You can rejoin from Discover while it is still live.',
      confirmLabel: 'Leave',
      cancelLabel: 'Stay',
    );
    if (!leave || !mounted) {
      return;
    }
    await _session.leave();
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _endShow(SessionRoomState room) async {
    final bool end = await showSocioConfirm(
      context,
      title: 'End this show?',
      message: 'Everyone in the room is told the show has ended. Results stay '
          'in your inbox for reference.',
      confirmLabel: 'End show',
      cancelLabel: 'Keep going',
      destructive: true,
    );
    if (!end || !mounted) {
      return;
    }
    final String? error = await _session.endSession();
    if (!mounted) {
      return;
    }
    if (error != null) {
      showSocioSnack(context, error, isError: true);
      return;
    }
    showSocioSnack(context, 'Show ended.');
    Navigator.of(context).pop();
  }

  Future<void> _nextRound() async {
    final String? error = await _session.advanceRound();
    if (error != null) {
      await _report(error);
    }
  }

  Future<void> _blockHost(UserProfile host) async {
    final AppController app = SocioScope.read(context);
    final bool confirmed = await showSocioConfirm(
      context,
      title: 'Block ${host.displayName}?',
      message: 'Their sessions stop appearing in Discover, and they cannot '
          'invite you or call you.',
      confirmLabel: 'Block',
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }
    await app.blockUser(host, note: 'Blocked from a show');
    if (!mounted) {
      return;
    }
    showSocioSnack(context, '${host.displayName} is blocked.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Interactive show'),
        actions: <Widget>[
          AnimatedBuilder(
            animation: _session,
            builder: (BuildContext context, Widget? _) {
              final SessionRoomState? room = _session.room;
              if (room == null) {
                return const SizedBox.shrink();
              }
              return PopupMenuButton<String>(
                tooltip: 'Show options',
                onSelected: (String value) {
                  switch (value) {
                    case 'report':
                      showReportSheet(
                        context,
                        reportedUser: room.session.host,
                        sessionId: room.session.id,
                      );
                      break;
                    case 'block':
                      _blockHost(room.session.host);
                      break;
                    case 'leave':
                      _leave();
                      break;
                  }
                },
                itemBuilder: (BuildContext context) =>
                    const <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'report',
                    child: Text('Report a problem'),
                  ),
                  PopupMenuItem<String>(
                    value: 'block',
                    child: Text('Block host'),
                  ),
                  PopupMenuItem<String>(
                    value: 'leave',
                    child: Text('Leave show'),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: _session,
        builder: (BuildContext context, Widget? _) {
          return _session.state.when(
            onLoading: () => const Center(
              child: SocioLoading(message: 'Joining the show…'),
            ),
            onError: (Object error) => Center(
              child: SocioErrorView(
                message: 'We could not open this show.',
                onRetry: _session.load,
              ),
            ),
            onData: (SessionRoomState room) {
              if (room.hasEnded) {
                return const Center(
                  child: SocioEmptyView(
                    icon: Icons.nights_stay_rounded,
                    title: 'This show has ended',
                    message: 'Ask the host to run another one — it is usually '
                        'worth it.',
                  ),
                );
              }
              return _ShowBody(
                room: room,
                busy: _session.isBusy,
                onVote: (String optionId) async =>
                    _report(await _session.vote(optionId)),
                onRespond: (String response) async =>
                    _report(await _session.respond(response)),
                onReveal: () async => _report(await _session.revealRound()),
                onNextRound: _nextRound,
                onEndShow: () => _endShow(room),
                onChat: _openChat,
                onLeave: _leave,
                onRequestToSpeak: () async =>
                    _report(await _session.requestToSpeak()),
                onCancelRequest: () async =>
                    _report(await _session.cancelRequest()),
              );
            },
          );
        },
      ),
    );
  }
}

class _ShowBody extends StatelessWidget {
  const _ShowBody({
    required this.room,
    required this.busy,
    required this.onVote,
    required this.onRespond,
    required this.onReveal,
    required this.onNextRound,
    required this.onEndShow,
    required this.onChat,
    required this.onLeave,
    required this.onRequestToSpeak,
    required this.onCancelRequest,
  });

  final SessionRoomState room;
  final bool busy;
  final ValueChanged<String> onVote;
  final ValueChanged<String> onRespond;
  final VoidCallback onReveal;
  final VoidCallback onNextRound;
  final VoidCallback onEndShow;
  final VoidCallback onChat;
  final VoidCallback onLeave;
  final VoidCallback onRequestToSpeak;
  final VoidCallback onCancelRequest;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ShowRound? round = room.activeRound;

    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              SocioSpace.md,
              SocioSpace.xs,
              SocioSpace.md,
              SocioSpace.lg,
            ),
            children: <Widget>[
              _ShowHeader(room: room),
              const SizedBox(height: SocioSpace.md),
              if (round == null)
                const SocioEmptyView(
                  icon: Icons.schedule_rounded,
                  title: 'Waiting for the first round',
                  message: 'The host will start things off shortly.',
                )
              else ...<Widget>[
                SocioCard(
                  padding: const EdgeInsets.all(SocioSpace.md),
                  child: RoundView(
                    round: round,
                    canModerate: room.canModerate,
                    busy: busy,
                    onVote: onVote,
                    onRespond: onRespond,
                    onReveal: onReveal,
                  ),
                ),
                if (room.canModerate && round.isRevealed) ...<Widget>[
                  const SizedBox(height: SocioSpace.sm),
                  SocioButton(
                    label: room.isOnLastRound ? 'End show' : 'Next round',
                    icon: room.isOnLastRound
                        ? Icons.stop_circle_outlined
                        : Icons.skip_next_rounded,
                    size: SocioButtonSize.medium,
                    expand: true,
                    onPressed: busy
                        ? null
                        : room.isOnLastRound
                            ? onEndShow
                            : onNextRound,
                  ),
                ],
                if (!room.canModerate && round.isRevealed)
                  Padding(
                    padding: const EdgeInsets.only(top: SocioSpace.sm),
                    child: Text(
                      room.isOnLastRound
                          ? 'That was the last round. Thanks for taking part.'
                          : 'Waiting for the host to start the next round.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
              if (room.session.showFormat == ShowFormat.openMicLounge) ...<Widget>[
                const SizedBox(height: SocioSpace.md),
                _SpeakingCard(
                  room: room,
                  busy: busy,
                  onRequestToSpeak: onRequestToSpeak,
                  onCancelRequest: onCancelRequest,
                ),
              ],
              const SizedBox(height: SocioSpace.md),
              Text(
                'Room rules',
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: SocioSpace.xs),
              for (final String rule in room.session.rules)
                Padding(
                  padding: const EdgeInsets.only(bottom: SocioSpace.xxs),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(
                        Icons.check_circle_outline_rounded,
                        size: 16,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: SocioSpace.xs),
                      Expanded(
                        child: Text(rule, style: theme.textTheme.bodySmall),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              SocioSpace.md,
              SocioSpace.xs,
              SocioSpace.md,
              SocioSpace.sm,
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: SocioButton(
                    label: 'Chat',
                    icon: Icons.chat_bubble_outline_rounded,
                    tone: SocioButtonTone.tonal,
                    onPressed: onChat,
                  ),
                ),
                const SizedBox(width: SocioSpace.xs),
                Expanded(
                  child: SocioButton(
                    label: room.isHost ? 'End show' : 'Leave',
                    icon: room.isHost
                        ? Icons.stop_circle_outlined
                        : Icons.logout_rounded,
                    tone: SocioButtonTone.outlined,
                    onPressed: onLeave,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ShowHeader extends StatelessWidget {
  const _ShowHeader({required this.room});

  final SessionRoomState room;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ShowFormat? format = room.session.showFormat;
    final double progress = room.rounds.isEmpty
        ? 0
        : room.roundNumber / room.rounds.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            ProfileAvatar(user: room.session.host, size: 44),
            const SizedBox(width: SocioSpace.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    room.session.title,
                    style: theme.textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Hosted by ${room.session.host.displayName}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (room.session.isLive) const LiveBadge(onDark: false),
          ],
        ),
        if (format != null) ...<Widget>[
          const SizedBox(height: SocioSpace.xs),
          SocioPill(
            label: '${format.label} · ${format.tagline}',
            icon: Icons.auto_awesome_rounded,
            dense: true,
          ),
        ],
        if (room.rounds.isNotEmpty) ...<Widget>[
          const SizedBox(height: SocioSpace.sm),
          Row(
            children: <Widget>[
              Text(
                'Round ${room.roundNumber} of ${room.rounds.length}',
                style: theme.textTheme.labelMedium,
              ),
              const SizedBox(width: SocioSpace.sm),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(SocioRadii.pill),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SpeakingCard extends StatelessWidget {
  const _SpeakingCard({
    required this.room,
    required this.busy,
    required this.onRequestToSpeak,
    required this.onCancelRequest,
  });

  final SessionRoomState room;
  final bool busy;
  final VoidCallback onRequestToSpeak;
  final VoidCallback onCancelRequest;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool pending =
        room.myRequestStatus == SpeakingRequestStatus.pending;
    return SocioCard(
      color: theme.colorScheme.surfaceContainer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('Open mic queue', style: theme.textTheme.titleSmall),
          const SizedBox(height: 2),
          Text(
            pending
                ? 'The host can see your request. Keep listening — they will '
                    'bring you up when it is your turn.'
                : 'This is a moderated queue: the host invites one person at a '
                    'time. First-timers are welcome.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: SocioSpace.sm),
          if (pending)
            SocioButton(
              label: 'Cancel request',
              tone: SocioButtonTone.text,
              icon: Icons.close_rounded,
              onPressed: busy ? null : onCancelRequest,
            )
          else if (room.canRequestToSpeak)
            SocioButton(
              label: 'Ask to speak',
              icon: Icons.pan_tool_alt_rounded,
              tone: SocioButtonTone.tonal,
              onPressed: busy ? null : onRequestToSpeak,
            ),
        ],
      ),
    );
  }
}
