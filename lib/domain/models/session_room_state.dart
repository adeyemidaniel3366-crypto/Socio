import 'chat_message.dart';
import 'participant.dart';
import 'show_round.dart';
import 'socio_session.dart';
import 'speaking_request.dart';
import 'user_profile.dart';

/// The live state of a room, show or call from one viewer's perspective.
///
/// Every transition returns a new state so the rules can be unit tested without
/// a widget tree, and so the UI can diff two states safely.
class SessionRoomState {
  const SessionRoomState({
    required this.session,
    required this.myUserId,
    required this.participants,
    this.speakingRequests = const <SpeakingRequest>[],
    this.messages = const <ChatMessage>[],
    this.rounds = const <ShowRound>[],
    this.activeRoundIndex = 0,
    this.myRole = ParticipantRole.listener,
    this.isMicMuted = true,
    this.isCameraOn = false,
    this.myRequestStatus = SpeakingRequestStatus.none,
    this.stageLimit = 6,
    this.hasEnded = false,
    this.callStartedAt,
  });

  final SocioSession session;
  final String myUserId;
  final List<Participant> participants;

  /// Requests in every status; [pendingRequests] filters the queue.
  final List<SpeakingRequest> speakingRequests;
  final List<ChatMessage> messages;
  final List<ShowRound> rounds;
  final int activeRoundIndex;

  /// Role recorded when the viewer joined; [effectiveRole] prefers the value
  /// on the participant entry.
  final ParticipantRole myRole;
  final bool isMicMuted;
  final bool isCameraOn;
  final SpeakingRequestStatus myRequestStatus;

  /// How many audience members may be on stage at once.
  final int stageLimit;
  final bool hasEnded;

  /// Set for private calls so the UI can show a call timer.
  final DateTime? callStartedAt;

  Participant? get me {
    for (final Participant participant in participants) {
      if (participant.user.id == myUserId) {
        return participant;
      }
    }
    return null;
  }

  ParticipantRole get effectiveRole => me?.role ?? myRole;

  bool get canModerate => effectiveRole.canModerate;
  bool get isHost => effectiveRole == ParticipantRole.host;

  /// Hosts, co-hosts and promoted audience members.
  List<Participant> get onStage =>
      participants.where((Participant p) => p.isOnStage).toList();

  /// Audience members promoted to speaker.
  List<Participant> get stageSpeakers => participants
      .where((Participant p) => p.isOnStage && p.role == ParticipantRole.speaker)
      .toList();

  List<Participant> get audience =>
      participants.where((Participant p) => !p.isOnStage).toList();

  List<SpeakingRequest> get pendingRequests => speakingRequests
      .where((SpeakingRequest r) => r.status == SpeakingRequestStatus.pending)
      .toList();

  ShowRound? get activeRound {
    if (rounds.isEmpty) {
      return null;
    }
    final int index = activeRoundIndex.clamp(0, rounds.length - 1);
    return rounds[index];
  }

  int get roundNumber => rounds.isEmpty ? 0 : activeRoundIndex + 1;

  bool get hasRounds => rounds.isNotEmpty;
  bool get isOnLastRound => rounds.isEmpty || activeRoundIndex >= rounds.length - 1;

  /// Audience members may ask for a turn as long as they are not already on
  /// stage and do not have a request waiting.
  bool get canRequestToSpeak {
    if (hasEnded || session.kind == SessionKind.privateCall) {
      return false;
    }
    final Participant? user = me;
    if (user == null || user.isOnStage) {
      return false;
    }
    if (user.role.canModerate) {
      return false;
    }
    return myRequestStatus != SpeakingRequestStatus.pending;
  }

  bool get isAudience => !(me?.isOnStage ?? false);

  SessionRoomState joinedAs(Participant participant) {
    final List<Participant> updated = <Participant>[
      for (final Participant existing in participants)
        if (existing.user.id == participant.user.id) participant else existing,
    ];
    if (!updated.any((Participant p) => p.user.id == participant.user.id)) {
      updated.add(participant);
    }
    return copyWith(
      participants: updated,
      myRole: participant.role,
      isMicMuted: participant.isMuted,
      isCameraOn: participant.isCameraOn,
    );
  }

  /// Asks the host for a turn on stage.
  SessionRoomState requestToSpeak({
    required String requestId,
    required DateTime now,
    String note = '',
  }) {
    if (hasEnded) {
      throw const SocioRuleViolation('This session has already ended.');
    }
    final Participant? user = me;
    if (user == null) {
      throw const SocioRuleViolation('Join the room before asking to speak.');
    }
    if (user.isOnStage) {
      throw const SocioRuleViolation('You are already on stage.');
    }
    if (myRequestStatus == SpeakingRequestStatus.pending) {
      throw const SocioRuleViolation(
        'Your request is already waiting for the host.',
      );
    }
    return copyWith(
      speakingRequests: <SpeakingRequest>[
        ...speakingRequests,
        SpeakingRequest(
          id: requestId,
          user: user.user,
          requestedAt: now,
          note: note.trim(),
        ),
      ],
      myRequestStatus: SpeakingRequestStatus.pending,
      messages: <ChatMessage>[
        ...messages,
        _systemMessage('${user.user.firstName} asked to speak.', now),
      ],
    );
  }

  /// Takes back a request that is still pending.
  SessionRoomState withdrawRequest({required DateTime now}) {
    if (myRequestStatus != SpeakingRequestStatus.pending) {
      throw const SocioRuleViolation('You have no pending request to cancel.');
    }
    return copyWith(
      speakingRequests: <SpeakingRequest>[
        for (final SpeakingRequest request in speakingRequests)
          if (request.user.id == myUserId &&
              request.status == SpeakingRequestStatus.pending)
            request.copyWith(status: SpeakingRequestStatus.withdrawn)
          else
            request,
      ],
      myRequestStatus: SpeakingRequestStatus.withdrawn,
      messages: <ChatMessage>[
        ...messages,
        _systemMessage('You cancelled your speaking request.', now),
      ],
    );
  }

  /// Host action: approve or decline a pending request.
  SessionRoomState reviewRequest({
    required String requestId,
    required bool approve,
    required DateTime now,
  }) {
    if (!canModerate) {
      throw const SocioRuleViolation(
        'Only hosts and moderators can review speaking requests.',
      );
    }
    final int index = speakingRequests
        .indexWhere((SpeakingRequest request) => request.id == requestId);
    if (index < 0) {
      throw const SocioRuleViolation('That request no longer exists.');
    }
    final SpeakingRequest request = speakingRequests[index];
    if (request.status != SpeakingRequestStatus.pending) {
      throw const SocioRuleViolation('That request was already reviewed.');
    }
    if (approve && stageSpeakers.length >= stageLimit) {
      throw const SocioRuleViolation(
        'The stage is full. Remove a speaker before adding another.',
      );
    }

    final SpeakingRequestStatus status = approve
        ? SpeakingRequestStatus.approved
        : SpeakingRequestStatus.declined;
    final bool isMine = request.user.id == myUserId;

    List<Participant> nextParticipants = participants;
    if (approve) {
      nextParticipants = <Participant>[
        for (final Participant participant in participants)
          if (participant.user.id == request.user.id)
            participant.copyWith(
              isOnStage: true,
              role: ParticipantRole.speaker,
              isMuted: false,
              isSpeaking: true,
            )
          else
            participant,
      ];
    }

    return copyWith(
      participants: nextParticipants,
      speakingRequests: <SpeakingRequest>[
        for (int i = 0; i < speakingRequests.length; i++)
          if (i == index) request.copyWith(status: status) else speakingRequests[i],
      ],
      myRequestStatus: isMine ? status : myRequestStatus,
      isMicMuted: isMine && approve ? false : isMicMuted,
      messages: <ChatMessage>[
        ...messages,
        _systemMessage(
          approve
              ? '${request.user.firstName} joined the stage.'
              : '${request.user.firstName}\'s request was declined.',
          now,
        ),
      ],
    );
  }

  /// Host action: mute or unmute a speaker.
  SessionRoomState setMuted({
    required String userId,
    required bool muted,
    required DateTime now,
  }) {
    if (!canModerate) {
      throw const SocioRuleViolation('Only hosts can mute participants.');
    }
    final Participant? target = _participantById(userId);
    if (target == null) {
      throw const SocioRuleViolation('That person has left the session.');
    }
    if (target.role == ParticipantRole.host) {
      throw const SocioRuleViolation('The host cannot be muted.');
    }
    return copyWith(
      participants: <Participant>[
        for (final Participant participant in participants)
          if (participant.user.id == userId)
            participant.copyWith(isMuted: muted, isSpeaking: false)
          else
            participant,
      ],
      messages: <ChatMessage>[
        ...messages,
        _systemMessage(
          muted
              ? '${target.user.firstName} was muted by the host.'
              : '${target.user.firstName} was unmuted by the host.',
          now,
        ),
      ],
    );
  }

  /// Host action: move someone back to the audience.
  SessionRoomState removeFromStage({
    required String userId,
    required DateTime now,
  }) {
    if (!canModerate) {
      throw const SocioRuleViolation('Only hosts can remove participants.');
    }
    final Participant? target = _participantById(userId);
    if (target == null) {
      throw const SocioRuleViolation('That person has left the session.');
    }
    if (target.role == ParticipantRole.host) {
      throw const SocioRuleViolation('The host cannot be removed.');
    }
    final bool isMine = userId == myUserId;
    return copyWith(
      participants: <Participant>[
        for (final Participant participant in participants)
          if (participant.user.id == userId)
            participant.copyWith(
              isOnStage: false,
              role: ParticipantRole.listener,
              isMuted: true,
              isSpeaking: false,
            )
          else
            participant,
      ],
      myRequestStatus: isMine ? SpeakingRequestStatus.withdrawn : myRequestStatus,
      messages: <ChatMessage>[
        ...messages,
        _systemMessage(
          '${target.user.firstName} left the stage.',
          now,
        ),
      ],
    );
  }

  /// Steps down from the stage, back to the audience.
  ///
  /// Leaving is always allowed: nobody is trapped on stage by a host who is
  /// slow to respond.
  SessionRoomState leaveStage({required DateTime now}) {
    final Participant? user = me;
    if (user == null || !user.isOnStage) {
      throw const SocioRuleViolation('You are already in the audience.');
    }
    if (user.role == ParticipantRole.host) {
      throw const SocioRuleViolation(
        'Hosts stay on stage while the session is live.',
      );
    }
    return copyWith(
      participants: <Participant>[
        for (final Participant participant in participants)
          if (participant.user.id == myUserId)
            participant.copyWith(
              isOnStage: false,
              role: ParticipantRole.listener,
              isMuted: true,
              isSpeaking: false,
            )
          else
            participant,
      ],
      isMicMuted: true,
      myRequestStatus: SpeakingRequestStatus.withdrawn,
      messages: <ChatMessage>[
        ...messages,
        _systemMessage('You stepped down from the stage.', now),
      ],
    );
  }

  /// Toggles the viewer's microphone.
  SessionRoomState toggleMic() {
    final Participant? user = me;
    if (user == null) {
      throw const SocioRuleViolation('Join the session first.');
    }
    if (!user.isOnStage) {
      throw const SocioRuleViolation('Ask the host for a turn on stage first.');
    }
    final bool muted = !isMicMuted;
    return copyWith(
      isMicMuted: muted,
      participants: <Participant>[
        for (final Participant participant in participants)
          if (participant.user.id == myUserId)
            participant.copyWith(isMuted: muted, isSpeaking: !muted)
          else
            participant,
      ],
    );
  }

  /// Toggles the viewer's camera. Audio-only sessions never show video.
  SessionRoomState toggleCamera() {
    if (session.audioOnly) {
      throw const SocioRuleViolation('This session is audio only.');
    }
    final bool next = !isCameraOn;
    return copyWith(
      isCameraOn: next,
      participants: <Participant>[
        for (final Participant participant in participants)
          if (participant.user.id == myUserId)
            participant.copyWith(isCameraOn: next)
          else
            participant,
      ],
    );
  }

  /// Adds a chat message from the viewer.
  SessionRoomState addMessage(String text, {required DateTime now}) {
    final String trimmed = text.trim();
    if (trimmed.isEmpty) {
      throw const SocioRuleViolation('Write a message before sending.');
    }
    if (hasEnded) {
      throw const SocioRuleViolation('This session has ended.');
    }
    final Participant? user = me;
    return copyWith(
      messages: <ChatMessage>[
        ...messages,
        ChatMessage(
          id: 'msg-${now.microsecondsSinceEpoch}',
          text: trimmed,
          sentAt: now,
          authorName: user?.user.displayName ?? 'You',
          isMine: true,
        ),
      ],
    );
  }

  /// Records the viewer's vote or answer for the active round.
  SessionRoomState vote(String optionId) {
    return _updateActiveRound((ShowRound round) => round.vote(optionId));
  }

  /// Adds a free-text answer to the active prompt.
  SessionRoomState respond(String response) {
    return _updateActiveRound((ShowRound round) => round.addResponse(response));
  }

  /// Host action: reveal the outcome of the active round.
  SessionRoomState revealRound() {
    if (!canModerate) {
      throw const SocioRuleViolation('Only the host can reveal results.');
    }
    return _updateActiveRound((ShowRound round) => round.reveal());
  }

  /// Host action: move to the next round.
  SessionRoomState nextRound() {
    if (!canModerate) {
      throw const SocioRuleViolation('Only the host can advance the show.');
    }
    if (isOnLastRound) {
      throw const SocioRuleViolation('That was the last round of this show.');
    }
    return copyWith(activeRoundIndex: activeRoundIndex + 1);
  }

  /// Ends the session for everyone or leaves it as a participant; the
  /// distinction lives in the repository.
  SessionRoomState end({required DateTime now, required bool byHost}) {
    if (hasEnded) {
      return this;
    }
    return copyWith(
      hasEnded: true,
      messages: <ChatMessage>[
        ...messages,
        _systemMessage(
          byHost ? 'The host ended this session.' : 'You left the session.',
          now,
        ),
      ],
    );
  }

  Participant? _participantById(String userId) {
    for (final Participant participant in participants) {
      if (participant.user.id == userId) {
        return participant;
      }
    }
    return null;
  }

  SessionRoomState _updateActiveRound(ShowRound Function(ShowRound) update) {
    if (rounds.isEmpty) {
      throw const SocioRuleViolation('This show has no active round.');
    }
    final int index = activeRoundIndex.clamp(0, rounds.length - 1);
    final List<ShowRound> updated = List<ShowRound>.of(rounds);
    updated[index] = update(updated[index]);
    return copyWith(rounds: updated);
  }

  ChatMessage _systemMessage(String text, DateTime now) {
    return ChatMessage(
      id: 'sys-${now.microsecondsSinceEpoch}-${messages.length}',
      text: text,
      sentAt: now,
      isSystem: true,
    );
  }

  SessionRoomState copyWith({
    SocioSession? session,
    List<Participant>? participants,
    List<SpeakingRequest>? speakingRequests,
    List<ChatMessage>? messages,
    List<ShowRound>? rounds,
    int? activeRoundIndex,
    ParticipantRole? myRole,
    bool? isMicMuted,
    bool? isCameraOn,
    SpeakingRequestStatus? myRequestStatus,
    int? stageLimit,
    bool? hasEnded,
    DateTime? callStartedAt,
  }) {
    return SessionRoomState(
      session: session ?? this.session,
      myUserId: myUserId,
      participants: participants ?? this.participants,
      speakingRequests: speakingRequests ?? this.speakingRequests,
      messages: messages ?? this.messages,
      rounds: rounds ?? this.rounds,
      activeRoundIndex: activeRoundIndex ?? this.activeRoundIndex,
      myRole: myRole ?? this.myRole,
      isMicMuted: isMicMuted ?? this.isMicMuted,
      isCameraOn: isCameraOn ?? this.isCameraOn,
      myRequestStatus: myRequestStatus ?? this.myRequestStatus,
      stageLimit: stageLimit ?? this.stageLimit,
      hasEnded: hasEnded ?? this.hasEnded,
      callStartedAt: callStartedAt ?? this.callStartedAt,
    );
  }
}

/// Convenience: the participant entry for [UserProfile] in a list.
Participant? participantFor(List<Participant> participants, String userId) {
  for (final Participant participant in participants) {
    if (participant.user.id == userId) {
      return participant;
    }
  }
  return null;
}
