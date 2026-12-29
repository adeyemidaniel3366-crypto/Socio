import 'package:flutter_test/flutter_test.dart';
import 'package:socio/app/app_controller.dart';
import 'package:socio/data/in_memory_socio_repository.dart';
import 'package:socio/domain/domain.dart';

import '../support/fixtures.dart';

AppController buildController() {
  return AppController(
    repository: InMemorySocioRepository(
      latency: Duration.zero,
      clock: () => testNow,
    ),
    clock: () => testNow,
  );
}

void main() {
  group('initialisation', () {
    test('loads the user, sessions and inbox', () async {
      final AppController controller = buildController();
      addTearDown(controller.dispose);

      await controller.initialize();

      expect(controller.isLoading, isFalse);
      expect(controller.error, isNull);
      expect(controller.currentUser.handle, 'daniel');
      expect(controller.sessions, isNotEmpty);
      expect(controller.inbox, isNotEmpty);
      expect(controller.unreadInboxCount, greaterThan(0));
    });

    test('exposes live and upcoming sessions separately', () async {
      final AppController controller = buildController();
      addTearDown(controller.dispose);

      await controller.initialize();

      expect(controller.liveSessions, isNotEmpty);
      expect(controller.upcomingSessions, isNotEmpty);
      expect(
        controller.liveSessions.every((SocioSession s) => s.isLive),
        isTrue,
      );
      expect(controller.shows, isNotEmpty);
    });
  });

  group('inbox', () {
    test('marking read lowers the unread count', () async {
      final AppController controller = buildController();
      addTearDown(controller.dispose);
      await controller.initialize();
      final int before = controller.unreadInboxCount;
      final InboxItem unread = controller.inbox
          .firstWhere((InboxItem item) => !item.isRead);

      await controller.markInboxRead(unread.id);

      expect(controller.unreadInboxCount, before - 1);
      expect(
        controller.inbox
            .firstWhere((InboxItem item) => item.id == unread.id)
            .isRead,
        isTrue,
      );
    });

    test('mark all read clears the unread count in one update', () async {
      final AppController controller = buildController();
      addTearDown(controller.dispose);
      await controller.initialize();

      expect(controller.unreadInboxCount, greaterThan(0));
      int notifications = 0;
      controller.addListener(() => notifications++);

      await controller.markAllInboxRead();

      expect(controller.unreadInboxCount, 0);
      expect(controller.inbox.every((InboxItem item) => item.isRead), isTrue);
      expect(notifications, 1);
    });

    test('accepting an invitation returns the updated item', () async {
      final AppController controller = buildController();
      addTearDown(controller.dispose);
      await controller.initialize();

      final InboxItem? updated = await controller.respondToInvitation(
        'i-invite-vinyl',
        accept: true,
      );

      expect(updated, isNotNull);
      expect(updated!.isRead, isTrue);
    });
  });

  group('settings', () {
    test('theme changes are saved through the repository', () async {
      final AppController controller = buildController();
      addTearDown(controller.dispose);
      await controller.initialize();

      await controller.setThemePreference(ThemePreference.dark);

      expect(controller.settings.themePreference, ThemePreference.dark);
      final AppSettings stored = await controller.repository.loadSettings();
      expect(stored.themePreference, ThemePreference.dark);
    });

    test('accessibility toggles notify listeners', () async {
      final AppController controller = buildController();
      addTearDown(controller.dispose);
      await controller.initialize();
      int notifications = 0;
      controller.addListener(() => notifications++);

      await controller.updateAccessibility(
        controller.settings.accessibility.copyWith(reduceMotion: true),
      );

      expect(controller.settings.accessibility.reduceMotion, isTrue);
      expect(notifications, greaterThan(0));
    });
  });

  group('safety', () {
    test('blocking a user updates the blocked list and contacts', () async {
      final AppController controller = buildController();
      addTearDown(controller.dispose);
      await controller.initialize();
      final UserProfile person = controller.contacts.first.user;
      final int contactsBefore = controller.contacts.length;

      await controller.blockUser(person, note: 'Test');

      expect(controller.blockedAccounts, hasLength(1));
      expect(controller.contacts.length, contactsBefore - 1);
      expect(controller.isBlocked(person.id), isTrue);

      await controller.unblockUser(person.id);
      expect(controller.blockedAccounts, isEmpty);
    });

    test('a submitted report is exposed in the report history', () async {
      final AppController controller = buildController();
      addTearDown(controller.dispose);
      await controller.initialize();

      final ReportReceipt receipt = await controller.submitReport(
        const ReportDraft(
          reportedUser: friendUser,
          category: ReportCategory.harassment,
          details: 'Repeated insults in the chat.',
        ),
      );

      expect(controller.reportHistory.first.reference, receipt.reference);
    });
  });
}
