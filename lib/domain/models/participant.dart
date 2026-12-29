import 'user_profile.dart';

/// What a participant is allowed to do in a session.
enum ParticipantRole { host, coHost, moderator, speaker, listener }

extension ParticipantRoleX on ParticipantRole {
  String get label {
    switch (this) {
      case ParticipantRole.host:
        return 'Host';
      case ParticipantRole.coHost:
        return 'Co-host';
      case ParticipantRole.moderator:
        return 'Moderator';
      case ParticipantRole.speaker:
        return 'Speaker';
      case ParticipantRole.listener:
        return 'Listener';
    }
  }

  /// Hosts, co-hosts and moderators can manage the room.
  bool get canModerate =>
      this == ParticipantRole.host ||
      this == ParticipantRole.coHost ||
      this == ParticipantRole.moderator;
}

/// Reported network quality for a participant.
enum ConnectionQuality { good, fair, poor }

extension ConnectionQualityX on ConnectionQuality {
  String get label {
    switch (this) {
      case ConnectionQuality.good:
        return 'Strong connection';
      case ConnectionQuality.fair:
        return 'Unstable connection';
      case ConnectionQuality.poor:
        return 'Weak connection';
    }
  }
}

/// Someone in a live room, show or call.
class Participant {
  const Participant({
    required this.user,
    required this.role,
    this.isMuted = false,
    this.isSpeaking = false,
    this.isOnStage = false,
    this.isCameraOn = true,
    this.connectionQuality = ConnectionQuality.good,
  });

  final UserProfile user;
  final ParticipantRole role;

  /// A muted participant can be on stage without being heard.
  final bool isMuted;

  /// Drives the speaking ring; simulated by the prototype.
  final bool isSpeaking;

  /// True for hosts, co-hosts, and audience members the host promoted.
  final bool isOnStage;
  final bool isCameraOn;
  final ConnectionQuality connectionQuality;

  bool get canModerate => role.canModerate;
  bool get canSpeak => isOnStage && !isMuted;

  Participant copyWith({
    ParticipantRole? role,
    bool? isMuted,
    bool? isSpeaking,
    bool? isOnStage,
    bool? isCameraOn,
    ConnectionQuality? connectionQuality,
  }) {
    return Participant(
      user: user,
      role: role ?? this.role,
      isMuted: isMuted ?? this.isMuted,
      isSpeaking: isSpeaking ?? this.isSpeaking,
      isOnStage: isOnStage ?? this.isOnStage,
      isCameraOn: isCameraOn ?? this.isCameraOn,
      connectionQuality: connectionQuality ?? this.connectionQuality,
    );
  }
}
