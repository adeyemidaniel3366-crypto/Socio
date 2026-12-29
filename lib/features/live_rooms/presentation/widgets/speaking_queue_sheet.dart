import 'package:material_ui/material_ui.dart';

import '../../../../app/session_controller.dart';
import '../../../../app/theme/socio_theme.dart';
import '../../../../core/format/socio_format.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../../core/widgets/participant_tile.dart';
import '../../../../core/widgets/socio_button.dart';
import '../../../../core/widgets/socio_surfaces.dart';
import '../../../../domain/domain.dart';

/// Host tool: review speaking requests and manage who is on stage.
class SpeakingQueueSheet extends StatelessWidget {
  const SpeakingQueueSheet({
    super.key,
    required this.controller,
    required this.now,
  });

  final SessionController controller;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return AnimatedBuilder(
      animation: controller,
      builder: (BuildContext context, Widget? _) {
        final SessionRoomState? room = controller.room;
        if (room == null) {
          return const SizedBox(
            height: 220,
            child: SocioLoading(message: 'Loading the queue…'),
          );
        }

        final List<SpeakingRequest> pending = room.pendingRequests;
        final List<Participant> speakers = room.stageSpeakers;

        return Padding(
          padding: const EdgeInsets.fromLTRB(
            SocioSpace.md,
            0,
            SocioSpace.md,
            SocioSpace.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Speaking queue', style: theme.textTheme.titleLarge),
              const SizedBox(height: 2),
              Text(
                'Approve one person at a time. Everyone below asked to speak.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: SocioSpace.md),
              if (pending.isEmpty)
                const SocioEmptyView(
                  icon: Icons.pan_tool_alt_outlined,
                  title: 'Nobody is waiting',
                  message: 'Requests appear here while you are live.',
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: pending.length,
                    separatorBuilder: (BuildContext context, int index) =>
                        const Divider(height: 1),
                    itemBuilder: (BuildContext context, int index) {
                      final SpeakingRequest request = pending[index];
                      return Padding(
                        padding:
                            const EdgeInsets.symmetric(vertical: SocioSpace.xs),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            ParticipantTile(
                              participant: Participant(
                                user: request.user,
                                role: ParticipantRole.listener,
                              ),
                              trailing: SocioPill(
                                label: relativeTime(request.requestedAt, now),
                                dense: true,
                              ),
                            ),
                            if (request.note.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  52,
                                  0,
                                  SocioSpace.xs,
                                  SocioSpace.xs,
                                ),
                                child: Text(
                                  '“${request.note}”',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 52,
                                bottom: SocioSpace.xs,
                              ),
                              child: Row(
                                children: <Widget>[
                                  SocioButton(
                                    label: 'Approve',
                                    icon: Icons.check_rounded,
                                    size: SocioButtonSize.small,
                                    onPressed: controller.isBusy
                                        ? null
                                        : () => _review(context, request.id, true),
                                  ),
                                  const SizedBox(width: SocioSpace.xs),
                                  SocioButton(
                                    label: 'Decline',
                                    tone: SocioButtonTone.text,
                                    size: SocioButtonSize.small,
                                    onPressed: controller.isBusy
                                        ? null
                                        : () => _review(context, request.id, false),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              if (speakers.isNotEmpty) ...<Widget>[
                const SizedBox(height: SocioSpace.sm),
                Text('On stage', style: theme.textTheme.titleSmall),
                const SizedBox(height: SocioSpace.xs),
                for (final Participant speaker in speakers)
                  ParticipantTile(
                    participant: speaker,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        IconButton(
                          tooltip: speaker.isMuted ? 'Unmute' : 'Mute',
                          onPressed: () async {
                            final String? error = await controller.setMuted(
                              speaker.user.id,
                              muted: !speaker.isMuted,
                            );
                            if (error != null && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(error)),
                              );
                            }
                          },
                          icon: Icon(
                            speaker.isMuted
                                ? Icons.mic_off_rounded
                                : Icons.mic_rounded,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Move back to the audience',
                          onPressed: () async {
                            final String? error = await controller
                                .removeFromStage(speaker.user.id);
                            if (error != null && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(error)),
                              );
                            }
                          },
                          icon: const Icon(Icons.person_remove_alt_1_rounded),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _review(BuildContext context, String requestId, bool approve) async {
    final String? error =
        await controller.reviewRequest(requestId, approve: approve);
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }
}
