import 'package:flutter_test/flutter_test.dart';
import 'package:socio/domain/domain.dart';

import '../support/fixtures.dart';

void main() {
  group('microphone and camera rules', () {
    test('an audience member cannot unmute', () {
      final SessionRoomState room = buildRoom();

      expect(room.toggleMic, throwsA(isA<SocioRuleViolation>()));
    });

    test('a speaker toggles their own microphone', () {
      final SessionRoomState speaking = buildRoom(
        myRole: ParticipantRole.speaker,
        participants: <Participant>[
          Participant(
            user: hostUser,
            role: ParticipantRole.host,
            isOnStage: true,
          ),
          Participant(
            user: meUser,
            role: ParticipantRole.speaker,
            isOnStage: true,
          ),
        ],
      );

      final SessionRoomState muted = speaking.toggleMic();
      expect(muted.isMicMuted, isTrue);
      expect(participantFor(muted.participants, meUser.id)!.isMuted, isTrue);

      final SessionRoomState unmuted = muted.toggleMic();
      expect(unmuted.isMicMuted, isFalse);
    });

    test('audio-only sessions reject camera changes', () {
      final SessionRoomState audioOnly = SessionRoomState(
        session: SocioSession(
          id: 's-audio',
          title: 'Quiet room',
          summary: 'Audio only by design.',
          kind: SessionKind.liveRoom,
          category: SessionCategory.learning,
          visibility: SessionVisibility.public,
          status: SessionStatus.live,
          host: hostUser,
          audioOnly: true,
        ),
        myUserId: meUser.id,
        participants: const <Participant>[
          Participant(user: meUser, role: ParticipantRole.speaker, isOnStage: true),
        ],
        myRole: ParticipantRole.speaker,
      );

      expect(audioOnly.toggleCamera, throwsA(isA<SocioRuleViolation>()));
    });
  });

  group('chat', () {
    test('blank messages are rejected', () {
      expect(
        () => buildRoom().addMessage('  ', now: testNow),
        throwsA(isA<SocioRuleViolation>()),
      );
    });

    test('a message is appended and marked as mine', () {
      final SessionRoomState next =
          buildRoom().addMessage('Hello room', now: testNow);

      expect(next.messages.last.text, 'Hello room');
      expect(next.messages.last.isMine, isTrue);
      expect(next.messages.last.authorName, meUser.displayName);
    });
  });

  group('session lifecycle', () {
    test('ending marks the room as finished and closes chat', () {
      final SessionRoomState ended =
          buildRoom().end(now: testNow, byHost: true);

      expect(ended.hasEnded, isTrue);
      expect(
        () => ended.addMessage('Still here?', now: testNow),
        throwsA(isA<SocioRuleViolation>()),
      );
    });

    test('ending twice keeps the original state', () {
      final SessionRoomState ended =
          buildRoom().end(now: testNow, byHost: true);

      expect(ended.end(now: testNow, byHost: true).hasEnded, isTrue);
    });

    test('there is no speaking queue inside a private call', () {
      final SessionRoomState call = buildRoom(
        kind: SessionKind.privateCall,
        visibility: SessionVisibility.private,
      );

      expect(call.canRequestToSpeak, isFalse);
      expect(
        () => call.requestToSpeak(requestId: 'req', now: testNow),
        throwsA(isA<SocioRuleViolation>()),
      );
    });
  });

  group('show rounds', () {
    test('only the host can reveal results', () {
      final SessionRoomState room = buildRoom(rounds: <ShowRound>[buildPoll()]);

      expect(room.revealRound, throwsA(isA<SocioRuleViolation>()));
    });

    test('the host advances to the next round', () {
      final SessionRoomState hosted = buildHostedRoom(
        rounds: <ShowRound>[buildPoll(), buildPoll(id: 'round-2')],
      );

      expect(hosted.roundNumber, 1);
      final SessionRoomState next = hosted.nextRound();
      expect(next.roundNumber, 2);
      expect(next.isOnLastRound, isTrue);
      expect(next.nextRound, throwsA(isA<SocioRuleViolation>()));
    });

    test('voting updates the active round only', () {
      final SessionRoomState hosted = buildHostedRoom(
        rounds: <ShowRound>[buildPoll(), buildPoll(id: 'round-2')],
      );

      final SessionRoomState voted = hosted.vote('a');

      expect(voted.rounds[0].myOptionId, 'a');
      expect(voted.rounds[1].myOptionId, isNull);
      expect(voted.activeRound!.totalVotes, 5);
    });
  });
}
