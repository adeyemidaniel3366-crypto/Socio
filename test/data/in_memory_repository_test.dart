import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:socio/core/errors/app_failure.dart';
import 'package:socio/data/in_memory_socio_repository.dart';
import 'package:socio/data/socio_repository.dart';
import 'package:socio/domain/domain.dart';

import '../support/fixtures.dart';

SocioRepository buildRepository() => InMemorySocioRepository(
      latency: Duration.zero,
      clock: () => testNow,
    );

void main() {
  group('bootstrap', () {
    test('returns the signed-in user and seeded content', () async {
      final SocioRepository repository = buildRepository();

      final SocioBootstrap bootstrap = await repository.bootstrap();

      expect(bootstrap.currentUser.handle, 'daniel');
      expect(bootstrap.sessions, isNotEmpty);
      expect(bootstrap.inbox, isNotEmpty);
      expect(bootstrap.contacts, isNotEmpty);
      expect(bootstrap.settings.themePreference, ThemePreference.system);
    });
  });

  group('discovery', () {
    test('lists only public, non-private sessions', () async {
      final SocioRepository repository = buildRepository();

      final List<SocioSession> sessions = await repository.discoverSessions();

      expect(sessions, isNotEmpty);
      expect(
        sessions.every(
          (SocioSession session) =>
              session.visibility == SessionVisibility.public &&
              session.kind != SessionKind.privateCall,
        ),
        isTrue,
      );
      // The invite-only listening party must never appear publicly.
      expect(
        sessions.any((SocioSession session) => session.id == 's-invite'),
        isFalse,
      );
    });

    test('live sessions sort before upcoming ones', () async {
      final SocioRepository repository = buildRepository();

      final List<SocioSession> sessions = await repository.discoverSessions();
      final int firstUpcomingIndex = sessions.indexWhere(
        (SocioSession session) => session.isUpcoming,
      );
      final int lastLiveIndex =
          sessions.lastIndexWhere((SocioSession session) => session.isLive);

      if (firstUpcomingIndex != -1 && lastLiveIndex != -1) {
        expect(lastLiveIndex, lessThan(firstUpcomingIndex));
      }
    });

    test('filters by category and by query', () async {
      final SocioRepository repository = buildRepository();

      final List<SocioSession> music = await repository.discoverSessions(
        category: SessionCategory.music,
      );
      expect(
        music.every(
          (SocioSession session) => session.category == SessionCategory.music,
        ),
        isTrue,
      );

      final List<SocioSession> quiz =
          await repository.discoverSessions(query: 'quiz');
      expect(quiz, isNotEmpty);
      expect(
        quiz.every(
          (SocioSession session) =>
              session.title.toLowerCase().contains('quiz') ||
              session.summary.toLowerCase().contains('quiz'),
        ),
        isTrue,
      );

      final List<SocioSession> nothing =
          await repository.discoverSessions(query: 'zzzz-no-match');
      expect(nothing, isEmpty);
    });
  });

  group('creating sessions', () {
    test('rejects a title that is too short', () async {
      final SocioRepository repository = buildRepository();

      await expectLater(
        repository.createSession(
          const SessionDraft(
            title: 'Hi',
            summary: '',
            kind: SessionKind.liveRoom,
            category: SessionCategory.talk,
            visibility: SessionVisibility.public,
          ),
        ),
        throwsA(isA<AppFailure>()),
      );
    });

    test('requires a format for an interactive show', () async {
      final SocioRepository repository = buildRepository();

      await expectLater(
        repository.createSession(
          const SessionDraft(
            title: 'A show without a format',
            summary: '',
            kind: SessionKind.interactiveShow,
            category: SessionCategory.games,
            visibility: SessionVisibility.public,
          ),
        ),
        throwsA(isA<AppFailure>()),
      );
    });

    test('creates a live room hosted by the current user', () async {
      final SocioRepository repository = buildRepository();

      final SocioSession created = await repository.createSession(
        const SessionDraft(
          title: 'Open Studio Hours',
          summary: 'Bring a work in progress.',
          kind: SessionKind.liveRoom,
          category: SessionCategory.talk,
          visibility: SessionVisibility.public,
        ),
      );

      expect(created.host.id, isNotNull);
      expect(created.status, SessionStatus.live);
      expect(created.rules, isNotEmpty);

      final SessionRoomState room = await repository.loadRoom(created.id);
      expect(room.isHost, isTrue);
      expect(room.me!.isOnStage, isTrue);
      expect(room.messages, isNotEmpty);
    });

    test('creates show rounds for the chosen format', () async {
      final SocioRepository repository = buildRepository();

      final SocioSession created = await repository.createSession(
        const SessionDraft(
          title: 'Quickfire Quiz: Test Edition',
          summary: 'Three rounds.',
          kind: SessionKind.interactiveShow,
          category: SessionCategory.games,
          visibility: SessionVisibility.public,
          showFormat: ShowFormat.quickfireQuiz,
        ),
      );

      expect(created.showFormat, ShowFormat.quickfireQuiz);
      expect(created.roundCount, greaterThan(0));

      final SessionRoomState room = await repository.loadRoom(created.id);
      expect(room.rounds, hasLength(created.roundCount));
      expect(room.activeRound, isNotNull);
    });
  });

  group('private calls', () {
    test('a private call never appears in discovery', () async {
      final SocioRepository repository = buildRepository();
      final SocioBootstrap bootstrap = await repository.bootstrap();
      final List<CallContact> contacts = await repository.callContacts();

      final SocioSession call = await repository.startPrivateCall(
        invitees: <UserProfile>[contacts.first.user],
        withVideo: true,
      );

      expect(call.visibility, SessionVisibility.private);
      expect(call.kind, SessionKind.privateCall);

      final List<SocioSession> discovered =
          await repository.discoverSessions();
      expect(
        discovered.any((SocioSession session) => session.id == call.id),
        isFalse,
      );

      final SessionRoomState room = await repository.loadRoom(call.id);
      expect(room.participants, hasLength(2));
      expect(room.callStartedAt, isNotNull);
      expect(room.session.host.id, bootstrap.currentUser.id);
    });
  });

  group('room actions', () {
    test('a listener can request a turn and see it pending', () async {
      final SocioRepository repository = buildRepository();
      await repository.loadRoom('s-vinyl');

      final SessionRoomState next = await repository.requestToSpeak(
        's-vinyl',
        note: 'I grew up with this record.',
      );

      expect(next.myRequestStatus, SpeakingRequestStatus.pending);
      expect(
        next.pendingRequests.any(
          (SpeakingRequest request) => request.user.id == next.myUserId,
        ),
        isTrue,
      );
    });

    test('a host approves a request and the stage grows', () async {
      final SocioRepository repository = buildRepository();
      final SessionRoomState before = await repository.loadRoom('s-studio');
      final int speakersBefore = before.stageSpeakers.length;
      final String requestId = before.pendingRequests.first.id;

      final SessionRoomState after = await repository.reviewSpeakingRequest(
        's-studio',
        requestId: requestId,
        approve: true,
      );

      expect(after.stageSpeakers.length, speakersBefore + 1);
      expect(
        after.speakingRequests
            .firstWhere((SpeakingRequest r) => r.id == requestId)
            .status,
        SpeakingRequestStatus.approved,
      );
    });

    test('only the host can end a session for everyone', () async {
      final SocioRepository repository = buildRepository();
      await repository.loadRoom('s-vinyl');

      await expectLater(
        repository.endSession('s-vinyl'),
        throwsA(isA<AppFailure>()),
      );
    });

    test('the host ends their own session', () async {
      final SocioRepository repository = buildRepository();
      await repository.loadRoom('s-studio');

      final SessionRoomState ended = await repository.endSession('s-studio');

      expect(ended.hasEnded, isTrue);
      final SocioSession? session = await repository.sessionById('s-studio');
      expect(session!.status, SessionStatus.ended);
    });

    test('leaving marks the room as ended for the viewer', () async {
      final SocioRepository repository = buildRepository();
      await repository.loadRoom('s-rest');

      final SessionRoomState left = await repository.leaveRoom('s-rest');

      expect(left.hasEnded, isTrue);
    });
  });

  group('inbox', () {
    test('accepting an invitation marks it read and joins the session', () async {
      final SocioRepository repository = buildRepository();

      final InboxItem updated = await repository.respondToInvitation(
        'i-invite-vinyl',
        accept: true,
      );

      expect(updated.isRead, isTrue);
      final SessionRoomState room = await repository.loadRoom('s-vinyl');
      expect(room.me, isNotNull);
    });

    test('non-actionable items cannot be answered', () async {
      final SocioRepository repository = buildRepository();

      await expectLater(
        repository.respondToInvitation('i-reminder-bigquestion', accept: true),
        throwsA(isA<AppFailure>()),
      );
    });

    test('marking an item read persists', () async {
      final SocioRepository repository = buildRepository();

      await repository.markInboxRead('i-invite-vinyl');
      final List<InboxItem> inbox = await repository.inboxItems();

      expect(
        inbox.firstWhere((InboxItem item) => item.id == 'i-invite-vinyl').isRead,
        isTrue,
      );
    });

    test('marking all inbox items read persists in one operation', () async {
      final SocioRepository repository = buildRepository();

      await repository.markAllInboxRead();
      final List<InboxItem> inbox = await repository.inboxItems();

      expect(inbox, isNotEmpty);
      expect(inbox.every((InboxItem item) => item.isRead), isTrue);
    });
  });

  group('safety', () {
    test('blocking removes the contact and can be undone', () async {
      final SocioRepository repository = buildRepository();
      final List<CallContact> before = await repository.callContacts();
      final UserProfile person = before.first.user;

      await repository.blockAccount(person, note: 'Test block');

      expect(await repository.blockedAccounts(), hasLength(1));
      final List<CallContact> after = await repository.callContacts();
      expect(
        after.any((CallContact contact) => contact.user.id == person.id),
        isFalse,
      );

      await repository.unblockAccount(person.id);
      expect(await repository.blockedAccounts(), isEmpty);
    });

    test('"other" reports need a description', () async {
      final SocioRepository repository = buildRepository();

      await expectLater(
        repository.submitReport(
          const ReportDraft(
            reportedUser: friendUser,
            category: ReportCategory.other,
          ),
        ),
        throwsA(isA<AppFailure>()),
      );
    });

    test('a report returns a reference that is kept in history', () async {
      final SocioRepository repository = buildRepository();

      final ReportReceipt receipt = await repository.submitReport(
        const ReportDraft(
          reportedUser: friendUser,
          category: ReportCategory.spam,
          details: 'Sent the same advert five times.',
        ),
      );

      expect(receipt.reference, isNotEmpty);
      final List<ReportReceipt> history = await repository.reportHistory();
      expect(history.first.reference, receipt.reference);
    });
  });

  group('settings', () {
    test('settings survive repository recreation', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences preferences =
          await SharedPreferences.getInstance();
      final InMemorySocioRepository first = InMemorySocioRepository(
        latency: Duration.zero,
        preferences: preferences,
      );
      await first.saveSettings(
        const AppSettings(
          themePreference: ThemePreference.dark,
          privacy: PrivacySettings(allowInvites: false),
          accessibility: AccessibilitySettings(
            reduceMotion: true,
            highContrast: true,
          ),
          notifications: NotificationSettings(invites: false),
        ),
      );

      final InMemorySocioRepository restarted = InMemorySocioRepository(
        latency: Duration.zero,
        preferences: preferences,
      );
      final SocioBootstrap bootstrap = await restarted.bootstrap();

      expect(bootstrap.settings.themePreference, ThemePreference.dark);
      expect(bootstrap.settings.privacy.allowInvites, isFalse);
      expect(bootstrap.settings.accessibility.reduceMotion, isTrue);
      expect(bootstrap.settings.accessibility.highContrast, isTrue);
      expect(bootstrap.settings.notifications.invites, isFalse);
    });

    test('saved settings are returned on the next load', () async {
      final SocioRepository repository = buildRepository();

      await repository.saveSettings(
        const AppSettings(
          themePreference: ThemePreference.dark,
          accessibility: AccessibilitySettings(reduceMotion: true),
        ),
      );

      final AppSettings loaded = await repository.loadSettings();
      expect(loaded.themePreference, ThemePreference.dark);
      expect(loaded.accessibility.reduceMotion, isTrue);
    });
  });
}
