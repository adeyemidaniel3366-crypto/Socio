import 'dart:async';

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
import '../../live_rooms/presentation/widgets/room_chat_sheet.dart';
import '../../safety/presentation/report_sheet.dart';

/// A private call: small, quiet, and never listed anywhere.
class CallPage extends StatefulWidget {
  const CallPage({super.key, required this.sessionId});

  final String sessionId;

  @override
  State<CallPage> createState() => _CallPageState();
}

class _CallPageState extends State<CallPage> {
  SessionController? _controller;
  Timer? _ticker;
  Duration _elapsed = Duration.zero;
  late final DateTime Function() _clock;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller == null) {
      final AppController app = SocioScope.read(context);
      _clock = app.clock;
      _controller = SessionController(
        repository: app.repository,
        sessionId: widget.sessionId,
      );
      _controller!.load();
      _ticker = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
        final SessionRoomState? room = _controller?.room;
        final DateTime? startedAt = room?.callStartedAt;
        if (!mounted || startedAt == null) {
          return;
        }
        setState(() {
          _elapsed = _clock().difference(startedAt);
        });
      });
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  SessionController get _session => _controller!;

  Future<void> _endCall() async {
    final SessionRoomState? room = _session.room;
    if (room == null) {
      Navigator.of(context).maybePop();
      return;
    }
    final bool confirmed = await showSocioConfirm(
      context,
      title: room.isHost ? 'End this call?' : 'Leave this call?',
      message: room.isHost
          ? 'The call closes for everyone. Nothing is recorded.'
          : 'You can call back from the Calls tab at any time.',
      confirmLabel: room.isHost ? 'End call' : 'Leave',
      cancelLabel: 'Stay',
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }
    final String? error = room.isHost
        ? await _session.endSession()
        : await _session.leave();
    if (!mounted) {
      return;
    }
    if (error != null) {
      showSocioSnack(context, error, isError: true);
      return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _copyInvite() async {
    await Clipboard.setData(
      ClipboardData(text: 'https://socio.app/s/${widget.sessionId}'),
    );
    if (!mounted) {
      return;
    }
    showSocioSnack(context, 'Call link copied. Only people you send it to can join.');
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

  @override
  Widget build(BuildContext context) {
    final SocioColors colors = SocioTheme.colorsOf(context);
    return Scaffold(
      backgroundColor: colors.callSurface,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[colors.stageTop, colors.callSurface],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: AnimatedBuilder(
            animation: _session,
            builder: (BuildContext context, Widget? _) {
              return _session.state.when(
                onLoading: () => const Center(
                  child: SocioLoading(message: 'Connecting…'),
                ),
                onError: (Object error) => Center(
                  child: SocioErrorView(
                    message: 'We could not connect this call.',
                    onRetry: _session.load,
                  ),
                ),
                onData: (SessionRoomState room) {
                  if (room.hasEnded) {
                    return _CallEndedView(
                      onDone: () => Navigator.of(context).maybePop(),
                    );
                  }
                  return Column(
                    children: <Widget>[
                      _CallHeader(room: room, elapsed: _elapsed),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(SocioSpace.md),
                          child: _CallGrid(
                            room: room,
                            onParticipantTap: (Participant participant) {
                              showModalBottomSheet<void>(
                                context: context,
                                builder: (BuildContext sheetContext) => SafeArea(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      ListTile(
                                        leading: ProfileAvatar(
                                          user: participant.user,
                                          size: 40,
                                        ),
                                        title: Text(participant.user.displayName),
                                        subtitle: Text(
                                          '@${participant.user.handle}',
                                        ),
                                      ),
                                      ListTile(
                                        leading: const Icon(Icons.flag_outlined),
                                        title: const Text('Report this person'),
                                        onTap: () {
                                          Navigator.of(sheetContext).pop();
                                          showReportSheet(
                                            context,
                                            reportedUser: participant.user,
                                            sessionId: room.session.id,
                                          );
                                        },
                                      ),
                                      ListTile(
                                        leading: const Icon(Icons.block_rounded),
                                        title: const Text('Leave call and block'),
                                        onTap: () async {
                                          Navigator.of(sheetContext).pop();
                                          await SocioScope.read(context)
                                              .blockUser(participant.user);
                                          if (!context.mounted) {
                                            return;
                                          }
                                          showSocioSnack(
                                            context,
                                            '${participant.user.displayName} is blocked.',
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: SocioSpace.md,
                        ),
                        child: Text(
                          'Private call · not recorded · only invited people',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: colors.onStage.withValues(alpha: 0.6),
                              ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: SocioSpace.sm),
                      _CallControls(
                        room: room,
                        busy: _session.isBusy,
                        onToggleMic: () async {
                          final String? error = await _session.toggleMic();
                          if (error != null && mounted) {
                            showSocioSnack(context, error, isError: true);
                          }
                        },
                        onToggleCamera: () async {
                          final String? error = await _session.toggleCamera();
                          if (error != null && mounted) {
                            showSocioSnack(context, error, isError: true);
                          }
                        },
                        onChat: _openChat,
                        onInvite: _copyInvite,
                        onEnd: _endCall,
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

class _CallHeader extends StatelessWidget {
  const _CallHeader({required this.room, required this.elapsed});

  final SessionRoomState room;
  final Duration elapsed;

  @override
  Widget build(BuildContext context) {
    final SocioColors colors = SocioTheme.colorsOf(context);
    final ConnectionQuality quality = room.me?.connectionQuality ??
        ConnectionQuality.good;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SocioSpace.sm,
        SocioSpace.xs,
        SocioSpace.sm,
        0,
      ),
      child: Row(
        children: <Widget>[
          IconButton(
            tooltip: 'Minimise',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.keyboard_arrow_down_rounded),
            color: colors.onStage,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  room.session.title,
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(color: colors.onStage),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Row(
                  children: <Widget>[
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: quality == ConnectionQuality.good
                            ? colors.success
                            : colors.warning,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${clockLabel(elapsed)} · ${quality.label}',
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(color: colors.onStage.withValues(alpha: 0.8)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SocioPill(
            label: room.session.visibility.label,
            icon: Icons.lock_outline_rounded,
            background: Colors.white.withValues(alpha: 0.12),
            foreground: colors.onStage,
            dense: true,
          ),
        ],
      ),
    );
  }
}

class _CallGrid extends StatelessWidget {
  const _CallGrid({required this.room, required this.onParticipantTap});

  final SessionRoomState room;
  final ValueChanged<Participant> onParticipantTap;

  @override
  Widget build(BuildContext context) {
    final List<Participant> people = room.onStage;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int columns = people.length <= 2 ? 1 : 2;
        const double spacing = SocioSpace.sm;
        final double width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: <Widget>[
            for (final Participant participant in people)
              SizedBox(
                width: width,
                child: StageTile(
                  participant: participant,
                  aspectRatio: columns == 1 ? 1.15 : 0.85,
                  onTap: () => onParticipantTap(participant),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CallControls extends StatelessWidget {
  const _CallControls({
    required this.room,
    required this.busy,
    required this.onToggleMic,
    required this.onToggleCamera,
    required this.onChat,
    required this.onInvite,
    required this.onEnd,
  });

  final SessionRoomState room;
  final bool busy;
  final VoidCallback onToggleMic;
  final VoidCallback onToggleCamera;
  final VoidCallback onChat;
  final VoidCallback onInvite;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final SocioColors colors = SocioTheme.colorsOf(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SocioSpace.md,
        0,
        SocioSpace.md,
        SocioSpace.md,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: <Widget>[
          _CallControl(
            label: room.isMicMuted ? 'Unmute' : 'Mute',
            icon: room.isMicMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
            active: !room.isMicMuted,
            onPressed: busy ? null : onToggleMic,
          ),
          if (!room.session.audioOnly)
            _CallControl(
              label: room.isCameraOn ? 'Camera off' : 'Camera on',
              icon: room.isCameraOn
                  ? Icons.videocam_rounded
                  : Icons.videocam_off_rounded,
              active: room.isCameraOn,
              onPressed: busy ? null : onToggleCamera,
            ),
          _CallControl(
            label: 'Chat',
            icon: Icons.chat_bubble_outline_rounded,
            onPressed: onChat,
          ),
          _CallControl(
            label: 'Invite',
            icon: Icons.person_add_alt_rounded,
            onPressed: onInvite,
          ),
          _CallControl(
            label: 'End',
            icon: Icons.call_end_rounded,
            danger: true,
            onPressed: onEnd,
          ),
        ],
      ),
    );
  }
}

class _CallControl extends StatelessWidget {
  const _CallControl({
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
            : Colors.white.withValues(alpha: 0.12);
    final Color foreground = danger
        ? Colors.white
        : active
            ? colors.callSurface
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
            minimumSize: const Size(52, 52),
          ),
          icon: Icon(icon, size: 24),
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

class _CallEndedView extends StatelessWidget {
  const _CallEndedView({required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final SocioColors colors = SocioTheme.colorsOf(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.call_end_rounded, size: 44, color: colors.onStage),
          const SizedBox(height: SocioSpace.sm),
          Text(
            'Call ended',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(color: colors.onStage),
          ),
          const SizedBox(height: SocioSpace.xxs),
          Text(
            'Nothing was recorded.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onStage.withValues(alpha: 0.75),
                ),
          ),
          const SizedBox(height: SocioSpace.lg),
          SocioButton(
            label: 'Back to calls',
            tone: SocioButtonTone.tonal,
            icon: Icons.arrow_back_rounded,
            onPressed: onDone,
          ),
        ],
      ),
    );
  }
}
