import 'package:material_ui/material_ui.dart';

import '../../app/theme/socio_theme.dart';
import '../../domain/domain.dart';
import 'avatar_bubble.dart';
import 'socio_surfaces.dart';

/// A participant row: avatar, name and role. Used in rosters and queues.
class ParticipantTile extends StatelessWidget {
  const ParticipantTile({
    super.key,
    required this.participant,
    this.trailing,
    this.onTap,
    this.showRole = true,
  });

  final Participant participant;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showRole;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ParticipantRole role = participant.role;
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SocioRadii.control),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SocioSpace.xs,
            vertical: SocioSpace.xs,
          ),
          child: Row(
            children: <Widget>[
              ProfileAvatar(
                user: participant.user,
                size: 40,
                isSpeaking: participant.isSpeaking,
                showMuted: participant.isMuted && participant.isOnStage,
              ),
              const SizedBox(width: SocioSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      participant.user.displayName,
                      style: theme.textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '@${participant.user.handle}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (showRole && (role == ParticipantRole.host || role.canModerate))
                SocioPill(
                  label: role.label,
                  dense: true,
                  background: theme.colorScheme.primaryContainer,
                  foreground: theme.colorScheme.onPrimaryContainer,
                ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}

/// A stage tile for live rooms and calls.
///
/// Without a camera feed the tile shows the person's initials on a gradient,
/// which is also the honest "camera off" state rather than a fake video frame.
class StageTile extends StatelessWidget {
  const StageTile({
    super.key,
    required this.participant,
    this.onTap,
    this.aspectRatio = 0.82,
  });

  final Participant participant;
  final VoidCallback? onTap;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final SocioColors colors = SocioTheme.colorsOf(context);
    final bool showsVideo = participant.isCameraOn;
    final bool isSpeaking = participant.isSpeaking && !participant.isMuted;

    return Semantics(
      label: '${participant.user.displayName}, ${participant.role.label}'
          '${participant.isMuted ? ', muted' : ''}'
          '${isSpeaking ? ', speaking' : ''}',
      button: onTap != null,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(SocioRadii.card),
              gradient: showsVideo
                  ? LinearGradient(
                      colors: <Color>[
                        Color.lerp(
                              theme.colorScheme.primaryContainer,
                              colors.stageTop,
                              0.55,
                            ) ??
                            colors.stageTop,
                        colors.stageBottom,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : colors.stageGradient,
              border: Border.all(
                color: isSpeaking
                    ? colors.speakingRing
                    : Colors.white.withValues(alpha: 0.08),
                width: isSpeaking ? 3 : 1,
              ),
            ),
            child: Stack(
              children: <Widget>[
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      ProfileAvatar(
                        user: participant.user,
                        size: 56,
                        isSpeaking: isSpeaking,
                      ),
                      const SizedBox(height: SocioSpace.xs),
                      if (!showsVideo)
                        Text(
                          'Camera off',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onStage.withValues(alpha: 0.7),
                          ),
                        ),
                    ],
                  ),
                ),
                Positioned(
                  left: SocioSpace.xs,
                  right: SocioSpace.xs,
                  bottom: SocioSpace.xs,
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          participant.user.firstName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.onStage,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (participant.role == ParticipantRole.host)
                        Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: colors.accent,
                        ),
                      if (participant.isMuted)
                        Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: Icon(
                            Icons.mic_off_rounded,
                            size: 14,
                            color: colors.onStage.withValues(alpha: 0.8),
                          ),
                        ),
                    ],
                  ),
                ),
                if (participant.connectionQuality != ConnectionQuality.good)
                  Positioned(
                    top: SocioSpace.xs,
                    right: SocioSpace.xs,
                    child: Icon(
                      Icons.wifi_tethering_error_rounded,
                      size: 16,
                      color: colors.warning,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
