import 'package:flutter_test/flutter_test.dart';
import 'package:socio/domain/domain.dart';

import '../support/fixtures.dart';

void main() {
  group('speaking requests', () {
    test('a listener can ask to speak', () {
      final SessionRoomState state = buildRoom();

      final SessionRoomState next = state.requestToSpeak(
        requestId: 'req-1',
        now: testNow,
        note: 'I have a short question.',
      );

      expect(next.myRequestStatus, SpeakingRequestStatus.pending);
      expect(next.pendingRequests, hasLength(1));
      expect(next.pendingRequests.single.note, 'I have a short question.');
      expect(next.canRequestToSpeak, isFalse);
    });

    test('asking twice is rejected', () {
      final SessionRoomState pending = buildRoom().requestToSpeak(
        requestId: 'req-1',
        now: testNow,
      );

      expect(
        () => pending.requestToSpeak(requestId: 'req-2', now: testNow),
        throwsA(isA<SocioRuleViolation>()),
      );
    });

    test('a request can be withdrawn and re-sent', () {
      final SessionRoomState pending = buildRoom().requestToSpeak(
        requestId: 'req-1',
        now: testNow,
      );

      final SessionRoomState withdrawn = pending.withdrawRequest(now: testNow);

      expect(withdrawn.myRequestStatus, SpeakingRequestStatus.withdrawn);
      expect(withdrawn.pendingRequests, isEmpty);
      expect(withdrawn.canRequestToSpeak, isTrue);
    });

    test('a host approval moves the listener onto the stage', () {
      final SessionRoomState hosted = buildHostedRoom(
        speakingRequests: <SpeakingRequest>[buildRequest()],
      );

      final SessionRoomState approved = hosted.reviewRequest(
        requestId: 'req-1',
        approve: true,
        now: testNow,
      );

      final Participant? friend = participantFor(
        approved.participants,
        friendUser.id,
      );
      expect(friend, isNotNull);
      expect(friend!.isOnStage, isTrue);
      expect(friend.role, ParticipantRole.speaker);
      expect(friend.isMuted, isFalse);
      expect(approved.stageSpeakers, hasLength(1));
      expect(approved.pendingRequests, isEmpty);
    });

    test('a declined request leaves the listener in the audience', () {
      final SessionRoomState hosted = buildHostedRoom(
        speakingRequests: <SpeakingRequest>[buildRequest()],
      );

      final SessionRoomState declined = hosted.reviewRequest(
        requestId: 'req-1',
        approve: false,
        now: testNow,
      );

      final Participant? friend = participantFor(
        declined.participants,
        friendUser.id,
      );
      expect(friend!.isOnStage, isFalse);
      expect(
        declined.speakingRequests.single.status,
        SpeakingRequestStatus.declined,
      );
    });

    test('only hosts and moderators can review requests', () {
      final SessionRoomState listenerView = buildRoom(
        speakingRequests: <SpeakingRequest>[buildRequest()],
      );

      expect(
        () => listenerView.reviewRequest(
          requestId: 'req-1',
          approve: true,
          now: testNow,
        ),
        throwsA(isA<SocioRuleViolation>()),
      );
    });

    test('the stage limit blocks one more approval', () {
      final SessionRoomState hosted = buildHostedRoom(
        stageLimit: 0,
        speakingRequests: <SpeakingRequest>[buildRequest()],
      );

      expect(
        () => hosted.reviewRequest(
          requestId: 'req-1',
          approve: true,
          now: testNow,
        ),
        throwsA(isA<SocioRuleViolation>()),
      );
    });

    test('the same request cannot be reviewed twice', () {
      final SessionRoomState approved = buildHostedRoom(
        speakingRequests: <SpeakingRequest>[buildRequest()],
      ).reviewRequest(requestId: 'req-1', approve: true, now: testNow);

      expect(
        () => approved.reviewRequest(
          requestId: 'req-1',
          approve: true,
          now: testNow,
        ),
        throwsA(isA<SocioRuleViolation>()),
      );
    });

    test('a promoted speaker can step down again', () {
      final SessionRoomState speaking = buildRoom(
        myRole: ParticipantRole.speaker,
        myRequestStatus: SpeakingRequestStatus.approved,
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

      final SessionRoomState stepped = speaking.leaveStage(now: testNow);
      final Participant? me = participantFor(stepped.participants, meUser.id);

      expect(me!.isOnStage, isFalse);
      expect(me.role, ParticipantRole.listener);
      expect(me.isMuted, isTrue);
      expect(stepped.isMicMuted, isTrue);
    });

    test('the host cannot step down while live', () {
      final SessionRoomState hosted = buildHostedRoom();

      expect(
        () => hosted.leaveStage(now: testNow),
        throwsA(isA<SocioRuleViolation>()),
      );
    });
  });
}
