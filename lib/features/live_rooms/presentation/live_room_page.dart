import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_controller.dart';
import '../../../app/session_controller.dart';
import '../../../app/socio_scope.dart';
import '../../../app/theme/socio_theme.dart';
import '../../../core/format/socio_format.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/avatar_bubble.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/participant_tile.dart';
import '../../../core/widgets/socio_button.dart';
import '../../../core/widgets/socio_surfaces.dart';
import '../../../domain/domain.dart';
import '../../safety/presentation/report_sheet.dart';
import 'widgets/room_chat_sheet.dart';
import 'widgets/speaking_queue_sheet.dart';

/// A live room: stage at the top, audience below, host tools in reach.
class LiveRoomPage extends StatefulWidget {
  const LiveRoomPage({super.key, required this.sessionId});

  final String sessionId;

  @override
  State<LiveRoomPage> createState() => _LiveRoomPageState();
}

class _LiveRoomPageState extends State<LiveRoomPage> {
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

  Future<void> _askToSpeak() async {
    final String? note = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => const _AskToSpeakDialog(),
    );
    if (note == null || !mounted) {
      return;
    }
    await _report(await _session.requestToSpeak(note: note));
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

  Future<void> _openQueue() async {
    final DateTime now = SocioScope.read(context).clock();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) =>
          SpeakingQueueSheet(controller: _session, now: now),
    );
  }

  Future<void> _leave() async {
    final SessionRoomState? room = _session.room;
    if (room == null) {
      Navigator.of(context).maybePop();
      return;
    }
    if (room.isHost) {
      final bool end = await showSocioConfirm(
        context,
        title: 'End this session?',
        message: 'Ending closes the room for everyone on stage and in the '
            'audience. This cannot be undone.',
        confirmLabel: 'End for everyone',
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
      showSocioSnack(context, 'Session ended for everyone.');
      Navigator.of(context).pop();
      return;
    }

    final bool leave = await showSocioConfirm(
      context,
      title: 'Leave this room?',
      message: 'You can come back from Discover while the room is still live. '
          'The host will see that you left.',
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

  Future<void> _copyInviteLink() async {
    await Clipboard.setData(
      ClipboardData(text: 'https://socio.app/s/${widget.sessionId}'),
    );
    if (!mounted) {
      return;
    }
    showSocioSnack(context, 'Invite link copied.');
  }

  Future<void> _showParticipantActions(Participant participant) async {
    final SessionRoomState? room = _session.room;
    if (room == null) {
      return;
    }
    final bool isMe = participant.user.id == room.myUserId;
    final bool canModerate = room.canModerate && !isMe;

    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: ProfileAvatar(user: participant.user, size: 40),
                title: Text(participant.user.displayName),
                subtitle: Text(
                  '@${participant.user.handle} · ${participant.role.label}',
                ),
              ),
              const Divider(height: 1),
              if (canModerate && participant.isOnStage) ...<Widget>[
                ListTile(
                  leading: Icon(
                    participant.isMuted ? Icons.mic_rounded : Icons.mic_off_rounded,
                  ),
                  title: Text(participant.isMuted ? 'Unmute' : 'Mute'),
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    await _report(
                      await _session.setMuted(
                        participant.user.id,
                        muted: !participant.isMuted,
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.person_remove_alt_1_rounded),
                  title: const Text('Move back to the audience'),
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    await _report(
                      await _session.removeFromStage(participant.user.id),
                    );
                  },
                ),
              ],
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: const Text('Report this person'),
                onTap: () async {
                  Navigator.of(sheetContext).pop();
                  await showReportSheet(
                    context,
                    reportedUser: participant.user,
                    sessionId: widget.sessionId,
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.block_rounded),
                title: const Text('Block this person'),
                onTap: () async {
                  Navigator.of(sheetContext).pop();
                  await _block(participant.user);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _block(UserProfile user) async {
    final AppController app = SocioScope.read(context);
    final bool confirmed = await showSocioConfirm(
      context,
      title: 'Block ${user.displayName}?',
      message: 'They cannot invite you or call you, and their sessions stop '
          'appearing in Discover. You can unblock them from Settings.',
      confirmLabel: 'Block',
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }
    await app.blockUser(user, note: 'Blocked from a live room');
    if (!mounted) {
      return;
    }
    showSocioSnack(context, '${user.displayName} is blocked.');
  }

  @override
  Widget build(BuildContext context) {
    final SocioColors colors = SocioTheme.colorsOf(context);

    return Scaffold(
      backgroundColor: colors.stageTop,
      body: Container(
        decoration: BoxDecoration(gradient: colors.stageGradient),
        child: SafeArea(
          bottom: false,
          child: AnimatedBuilder(
            animation: _session,
            builder: (BuildContext context, Widget? _) {
              return _session.state.when(
                onLoading: () => const Center(
                  child: SocioLoading(message: 'Joining the room…'),
                ),
                onError: (Object error) => Center(
                  child: SocioErrorView(
                    message: error is Exception
                        ? 'We could not open this room.'
                        : 'Something went wrong while joining.',
                    onRetry: _session.load,
                  ),
                ),
                onData: (SessionRoomState room) {
                  if (room.hasEnded) {
                    return _EndedRoomView(
                      title: room.session.title,
                      onDone: () => Navigator.of(context).maybePop(),
                    );
                  }
                  return Column(
                    children: <Widget>[
                      _RoomTopBar(
                        room: room,
                        onLeave: _leave,
                        onCopyLink: _copyInviteLink,
                        onReport: () => showReportSheet(
                          context,
                          reportedUser: room.session.host,
                          sessionId: widget.sessionId,
                        ),
                        onBlockHost: () => _block(room.session.host),
                        onOpenQueue: _openQueue,
                        onEndSession: _leave,
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(
                            SocioSpace.md,
                            SocioSpace.sm,
                            SocioSpace.md,
                            SocioSpace.md,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      room.session.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(color: colors.onStage),
                                    ),
                                  ),
                                  SocioPill(
                                    label: room.session.visibility.label,
                                    icon: room.session.visibility ==
                                            SessionVisibility.public
                                        ? Icons.public_rounded
                                        : Icons.lock_outline_rounded,
                                    background:
                                        Colors.white.withValues(alpha: 0.14),
                                    foreground: colors.onStage,
                                    dense: true,
                                  ),
                                ],
                              ),
                              if (room.session.audioOnly) ...<Widget>[
                                const SizedBox(height: SocioSpace.xxs),
                                Text(
                                  'Audio only — cameras are off in this room.',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: colors.onStage
                                            .withValues(alpha: 0.75),
                                      ),
                                ),
                              ],
                              const SizedBox(height: SocioSpace.md),
                              if (room.isAudience && !room.isHost)
                                _ListenerBanner(
                                  room: room,
                                  onAskToSpeak: _askToSpeak,
                                  onCancel: () async => _report(
                                    await _session.cancelRequest(),
                                  ),
                                ),
                              if (room.me?.isOnStage ?? false)
                                _OnStageBanner(
                                  room: room,
                                  onStepDown: () async =>
                                      _report(await _session.leaveStage()),
                                ),
                              const SizedBox(height: SocioSpace.sm),
                              _StageGrid(
                                room: room,
                                onParticipantTap: _showParticipantActions,
                              ),
                              const SizedBox(height: SocioSpace.md),
                              _AudienceStrip(room: room),
                            ],
                          ),
                        ),
                      ),
                      _ControlBar(
                        room: room,
                        busy: _session.isBusy,
                        onToggleMic: () async =>
                            _report(await _session.toggleMic()),
                        onToggleCamera: () async =>
                            _report(await _session.toggleCamera()),
                        onAskToSpeak: _askToSpeak,
                        onCancelRequest: () async =>
                            _report(await _session.cancelRequest()),
                        onChat: _openChat,
                        onQueue: _openQueue,
                        onLeave: _leave,
                        onReaction: (String emoji) => showSocioSnack(
                          context,
                          'You sent $emoji to the room.',
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _RoomTopBar extends StatelessWidget {
  const _RoomTopBar({
    required this.room,
    required this.onLeave,
    required this.onCopyLink,
    required this.onReport,
    required this.onBlockHost,
    required this.onOpenQueue,
    required this.onEndSession,
  });

  final SessionRoomState room;
  final VoidCallback onLeave;
  final VoidCallback onCopyLink;
  final VoidCallback onReport;
  final VoidCallback onBlockHost;
  final VoidCallback onOpenQueue;
  final VoidCallback onEndSession;

  @override
  Widget build(BuildContext context) {
    final SocioColors colors = SocioTheme.colorsOf(context);
    final int pending = room.pendingRequests.length;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SocioSpace.xs,
        vertical: SocioSpace.xxs,
      ),
      child: Row(
        children: <Widget>[
          IconButton(
            tooltip: 'Leave room',
            onPressed: onLeave,
            icon: const Icon(Icons.close_rounded),
            color: colors.onStage,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  room.session.host.displayName,
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(color: colors.onStage),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${compactCount(room.session.audienceCount + room.participants.length)} here',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.onStage.withValues(alpha: 0.7),
                      ),
                ),
              ],
            ),
          ),
          if (room.canModerate)
            Padding(
              padding: const EdgeInsets.only(right: SocioSpace.xxs),
              child: TextButton.icon(
                onPressed: onOpenQueue,
                style: TextButton.styleFrom(
                  foregroundColor: colors.onStage,
                ),
                icon: const Icon(Icons.pan_tool_alt_rounded, size: 18),
                label: Text(pending == 0 ? 'Queue' : 'Queue · $pending'),
              ),
            ),
          PopupMenuButton<String>(
            tooltip: 'Room options',
            iconColor: colors.onStage,
            onSelected: (String value) {
              switch (value) {
                case 'copy':
                  onCopyLink();
                  break;
                case 'report':
                  onReport();
                  break;
                case 'block':
                  onBlockHost();
                  break;
                case 'end':
                  onEndSession();
                  break;
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'copy',
                child: Text('Copy invite link'),
              ),
              const PopupMenuItem<String>(
                value: 'report',
                child: Text('Report a problem'),
              ),
              const PopupMenuItem<String>(
                value: 'block',
                child: Text('Block host'),
              ),
              if (room.isHost)
                const PopupMenuItem<String>(
                  value: 'end',
                  child: Text('End session'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ListenerBanner extends StatelessWidget {
  const _ListenerBanner({
    required this.room,
    required this.onAskToSpeak,
    required this.onCancel,
  });

  final SessionRoomState room;
  final VoidCallback onAskToSpeak;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final SocioColors colors = SocioTheme.colorsOf(context);
    final SpeakingRequestStatus status = room.myRequestStatus;
    final String message = switch (status) {
      SpeakingRequestStatus.pending =>
        'Waiting for the host to review your request.',
      SpeakingRequestStatus.declined =>
        'The host could not bring you up this time. You can ask again later '
            'in the session.',
      SpeakingRequestStatus.approved => 'You are on stage.',
      SpeakingRequestStatus.withdrawn || SpeakingRequestStatus.none =>
        'You are listening. Ask the host for a turn whenever you are ready.',
    };

    return SocioCard(
      color: Colors.white.withValues(alpha: 0.08),
      showBorder: false,
      padding: const EdgeInsets.all(SocioSpace.sm),
      child: Row(
        children: <Widget>[
          Icon(
            status == SpeakingRequestStatus.pending
                ? Icons.hourglass_top_rounded
                : Icons.headphones_rounded,
            color: colors.onStage,
            size: 20,
          ),
          const SizedBox(width: SocioSpace.xs),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onStage,
                  ),
            ),
          ),
          const SizedBox(width: SocioSpace.xs),
          if (status == SpeakingRequestStatus.pending)
            TextButton(
              onPressed: onCancel,
              style: TextButton.styleFrom(foregroundColor: colors.accent),
              child: const Text('Cancel'),
            )
          else if (room.canRequestToSpeak)
            FilledButton.tonal(
              onPressed: onAskToSpeak,
              child: const Text('Ask to speak'),
            ),
        ],
      ),
    );
  }
}

class _OnStageBanner extends StatelessWidget {
  const _OnStageBanner({required this.room, required this.onStepDown});

  final SessionRoomState room;
  final VoidCallback onStepDown;

  @override
  Widget build(BuildContext context) {
    final SocioColors colors = SocioTheme.colorsOf(context);
    final bool isHost = room.isHost;
    return SocioCard(
      color: colors.speakingRing.withValues(alpha: 0.22),
      showBorder: false,
      padding: const EdgeInsets.all(SocioSpace.sm),
      child: Row(
        children: <Widget>[
          Icon(
            isHost ? Icons.mic_rounded : Icons.graphic_eq_rounded,
            color: colors.onStage,
            size: 20,
          ),
          const SizedBox(width: SocioSpace.xs),
          Expanded(
            child: Text(
              isHost
                  ? 'You are hosting. Approve speakers from the queue.'
                  : 'You are on stage. Unmute when you want to speak.',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: colors.onStage),
            ),
          ),
          if (!isHost)
            TextButton(
              onPressed: onStepDown,
              style: TextButton.styleFrom(foregroundColor: colors.accent),
              child: const Text('Step down'),
            ),
        ],
      ),
    );
  }
}

class _StageGrid extends StatelessWidget {
  const _StageGrid({required this.room, required this.onParticipantTap});

  final SessionRoomState room;
  final ValueChanged<Participant> onParticipantTap;

  @override
  Widget build(BuildContext context) {
    final List<Participant> stage = room.onStage;
    if (stage.isEmpty) {
      return SocioCard(
        color: Colors.white.withValues(alpha: 0.06),
        showBorder: false,
        child: Text(
          'The stage is quiet. The host will bring someone up soon.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: SocioTheme.colorsOf(context).onStage,
              ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int columns = constraints.maxWidth >= 620 ? 3 : 2;
        const double spacing = SocioSpace.sm;
        final double width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: <Widget>[
            for (final Participant participant in stage)
              SizedBox(
                width: width,
                child: StageTile(
                  participant: participant,
                  onTap: () => onParticipantTap(participant),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _AudienceStrip extends StatelessWidget {
  const _AudienceStrip({required this.room});

  final SessionRoomState room;

  @override
  Widget build(BuildContext context) {
    final SocioColors colors = SocioTheme.colorsOf(context);
    final List<Participant> audience = room.audience;
    return Row(
      children: <Widget>[
        for (final Participant participant in audience.take(5))
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: ProfileAvatar(user: participant.user, size: 28),
          ),
        const SizedBox(width: SocioSpace.xxs),
        Expanded(
          child: Text(
            audience.isEmpty
                ? 'No one in the audience yet'
                : '${personCount(audience.length)} listening',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colors.onStage.withValues(alpha: 0.8),
                ),
          ),
        ),
        if (room.canModerate && room.stageSpeakers.isNotEmpty)
          Text(
            '${room.stageSpeakers.length}/${room.stageLimit} on stage',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.onStage.withValues(alpha: 0.7),
                ),
          ),
      ],
    );
  }
}

class _ControlBar extends StatelessWidget {
  const _ControlBar({
    required this.room,
    required this.busy,
    required this.onToggleMic,
    required this.onToggleCamera,
    required this.onAskToSpeak,
    required this.onCancelRequest,
    required this.onChat,
    required this.onQueue,
    required this.onLeave,
    required this.onReaction,
  });

  final SessionRoomState room;
  final bool busy;
  final VoidCallback onToggleMic;
  final VoidCallback onToggleCamera;
  final VoidCallback onAskToSpeak;
  final VoidCallback onCancelRequest;
  final VoidCallback onChat;
  final VoidCallback onQueue;
  final VoidCallback onLeave;
  final ValueChanged<String> onReaction;

  @override
  Widget build(BuildContext context) {
    final SocioColors colors = SocioTheme.colorsOf(context);
    final bool onStage = room.me?.isOnStage ?? false;
    final SpeakingRequestStatus status = room.myRequestStatus;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        SocioSpace.sm,
        SocioSpace.xs,
        SocioSpace.sm,
        SocioSpace.sm,
      ),
      decoration: BoxDecoration(
        color: colors.stageBottom.withValues(alpha: 0.92),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: <Widget>[
            _RoomControl(
              label: room.isMicMuted ? 'Unmute' : 'Mute',
              icon: room.isMicMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
              active: !room.isMicMuted,
              onPressed: busy || !onStage ? null : onToggleMic,
            ),
            if (!room.session.audioOnly)
              _RoomControl(
                label: 'Camera',
                icon: room.isCameraOn
                    ? Icons.videocam_rounded
                    : Icons.videocam_off_rounded,
                active: room.isCameraOn,
                onPressed: busy ? null : onToggleCamera,
              ),
            if (room.isAudience && !room.isHost)
              _RoomControl(
                label: status == SpeakingRequestStatus.pending
                    ? 'Waiting'
                    : 'Ask to speak',
                icon: status == SpeakingRequestStatus.pending
                    ? Icons.hourglass_top_rounded
                    : Icons.pan_tool_alt_rounded,
                active: status == SpeakingRequestStatus.pending,
                onPressed: busy
                    ? null
                    : status == SpeakingRequestStatus.pending
                        ? onCancelRequest
                        : room.canRequestToSpeak
                            ? onAskToSpeak
                            : null,
              ),
            if (room.canModerate)
              _RoomControl(
                label: room.pendingRequests.isEmpty
                    ? 'Queue'
                    : 'Queue · ${room.pendingRequests.length}',
                icon: Icons.pan_tool_alt_rounded,
                active: room.pendingRequests.isNotEmpty,
                onPressed: busy ? null : onQueue,
              ),
            _RoomControl(
              label: 'Chat',
              icon: Icons.chat_bubble_outline_rounded,
              onPressed: onChat,
            ),
            PopupMenuButton<String>(
              tooltip: 'Send a reaction',
              onSelected: onReaction,
              itemBuilder: (BuildContext context) => const <PopupMenuEntry<String>>[
                PopupMenuItem<String>(value: '👏', child: Text('👏 Applause')),
                PopupMenuItem<String>(value: '❤️', child: Text('❤️ Love this')),
                PopupMenuItem<String>(value: '💡', child: Text('💡 Good point')),
                PopupMenuItem<String>(value: '🙌', child: Text('🙌 Same')),
              ],
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text('✨', style: TextStyle(fontSize: 18)),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'React',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.onStage.withValues(alpha: 0.85),
                        ),
                  ),
                ],
              ),
            ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: SocioSpace.xs),
            _RoomControl(
              label: 'Leave',
              icon: Icons.call_end_rounded,
              danger: true,
              onPressed: onLeave,
            ),
          ],
        ),
      ),
    );
  }
}

class _RoomControl extends StatelessWidget {
  const _RoomControl({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.active = false,
    this.danger = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool active;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final SocioColors colors = SocioTheme.colorsOf(context);
    final Color background = danger
        ? colors.danger
        : active
            ? Colors.white
            : Colors.white.withValues(alpha: 0.1);
    final Color foreground = danger
        ? Colors.white
        : active
            ? colors.stageBottom
            : colors.onStage;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        IconButton(
          tooltip: label,
          onPressed: onPressed,
          style: IconButton.styleFrom(
            backgroundColor: background,
            foregroundColor: foreground,
            disabledBackgroundColor: Colors.white.withValues(alpha: 0.05),
            disabledForegroundColor: colors.onStage.withValues(alpha: 0.35),
            minimumSize: const Size(48, 48),
          ),
          icon: Icon(icon, size: 22),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colors.onStage.withValues(alpha: 0.85),
              ),
        ),
      ],
    );
  }
}

class _AskToSpeakDialog extends StatefulWidget {
  const _AskToSpeakDialog();

  @override
  State<_AskToSpeakDialog> createState() => _AskToSpeakDialogState();
}

class _AskToSpeakDialogState extends State<_AskToSpeakDialog> {
  final TextEditingController _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ask to speak'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'The host decides who comes up. A short note helps them pick.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: SocioSpace.sm),
          TextField(
            controller: _note,
            maxLength: 120,
            maxLines: 2,
            decoration: const InputDecoration(
              hintText: 'Optional: what would you like to say?',
            ),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Not now'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_note.text.trim()),
          child: const Text('Send request'),
        ),
      ],
    );
  }
}

class _EndedRoomView extends StatelessWidget {
  const _EndedRoomView({required this.title, required this.onDone});

  final String title;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final SocioColors colors = SocioTheme.colorsOf(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(SocioSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.nights_stay_rounded,
              size: 48,
              color: colors.onStage,
            ),
            const SizedBox(height: SocioSpace.sm),
            Text(
              'That session has ended',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(color: colors.onStage),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: SocioSpace.xxs),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onStage.withValues(alpha: 0.75),
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: SocioSpace.lg),
            SocioButton(
              label: 'Back to Discover',
              icon: Icons.explore_rounded,
              tone: SocioButtonTone.tonal,
              onPressed: onDone,
            ),
          ],
        ),
      ),
    );
  }
}
