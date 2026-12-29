import 'package:socio/domain/domain.dart';

/// Synthetic people used across the test suite. No real personal data.
const UserProfile hostUser = UserProfile(
  id: 'u-host',
  displayName: 'Hana Host',
  handle: 'hanahost',
  isHost: true,
);

const UserProfile meUser = UserProfile(
  id: 'u-me',
  displayName: 'Miles Me',
  handle: 'milesme',
);

const UserProfile friendUser = UserProfile(
  id: 'u-friend',
  displayName: 'Femi Friend',
  handle: 'femifriend',
);

/// A fixed point in time so relative labels are stable.
final DateTime testNow = DateTime(2026, 3, 14, 19, 30);

SocioSession buildSession({
  String id = 's-test',
  SessionKind kind = SessionKind.liveRoom,
  SessionStatus status = SessionStatus.live,
  SessionVisibility visibility = SessionVisibility.public,
  UserProfile host = hostUser,
  ShowFormat? showFormat,
}) {
  return SocioSession(
    id: id,
    title: 'Test Room',
    summary: 'A room used by the test suite.',
    kind: kind,
    category: SessionCategory.talk,
    visibility: visibility,
    status: status,
    host: host,
    showFormat: showFormat,
  );
}

/// Builds a room state with sensible defaults for rule tests.
SessionRoomState buildRoom({
  SessionKind kind = SessionKind.liveRoom,
  SessionVisibility visibility = SessionVisibility.public,
  UserProfile host = hostUser,
  List<Participant>? participants,
  List<SpeakingRequest> speakingRequests = const <SpeakingRequest>[],
  List<ShowRound> rounds = const <ShowRound>[],
  int activeRoundIndex = 0,
  ParticipantRole myRole = ParticipantRole.listener,
  int stageLimit = 6,
  SpeakingRequestStatus myRequestStatus = SpeakingRequestStatus.none,
}) {
  final SocioSession session = buildSession(
    kind: kind,
    visibility: visibility,
    host: host,
  );
  return SessionRoomState(
    session: session,
    myUserId: meUser.id,
    participants: participants ??
        <Participant>[
          Participant(
            user: host,
            role: ParticipantRole.host,
            isOnStage: true,
          ),
          Participant(
            user: meUser,
            role: ParticipantRole.listener,
            isMuted: true,
          ),
          Participant(
            user: friendUser,
            role: ParticipantRole.listener,
            isMuted: true,
          ),
        ],
    speakingRequests: speakingRequests,
    rounds: rounds,
    activeRoundIndex: activeRoundIndex,
    myRole: myRole,
    stageLimit: stageLimit,
    myRequestStatus: myRequestStatus,
  );
}

/// A room where the current user is the host.
SessionRoomState buildHostedRoom({
  List<SpeakingRequest> speakingRequests = const <SpeakingRequest>[],
  List<ShowRound> rounds = const <ShowRound>[],
  int stageLimit = 6,
}) {
  return buildRoom(
    host: meUser,
    myRole: ParticipantRole.host,
    stageLimit: stageLimit,
    participants: <Participant>[
      Participant(user: meUser, role: ParticipantRole.host, isOnStage: true),
      Participant(user: friendUser, role: ParticipantRole.listener, isMuted: true),
    ],
    speakingRequests: speakingRequests,
    rounds: rounds,
  );
}

SpeakingRequest buildRequest({
  String id = 'req-1',
  UserProfile user = friendUser,
  SpeakingRequestStatus status = SpeakingRequestStatus.pending,
}) {
  return SpeakingRequest(
    id: id,
    user: user,
    requestedAt: testNow,
    status: status,
  );
}

ShowRound buildPoll({String id = 'round-1'}) {
  return ShowRound(
    id: id,
    kind: ShowRoundKind.poll,
    prompt: 'Which one?',
    options: const <RoundOption>[
      RoundOption(id: 'a', label: 'Option A', votes: 3),
      RoundOption(id: 'b', label: 'Option B', votes: 1),
    ],
  );
}
