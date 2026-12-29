import 'package:flutter/foundation.dart';

import '../data/socio_repository.dart';
import '../domain/domain.dart';

/// App-wide state: who is signed in, their settings, and the collections the
/// shell needs (sessions, inbox, contacts, blocks).
///
/// Feature screens own their own transient state; anything that must survive a
/// navigation lives here and is persisted through [SocioRepository].
class AppController extends ChangeNotifier {
  AppController({
    required this.repository,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now;

  final SocioRepository repository;
  final DateTime Function() clock;

  /// Notifies only when settings change, so the app shell can rebuild without
  /// rebuilding every route on unrelated updates.
  final ValueNotifier<AppSettings> settingsNotifier =
      ValueNotifier<AppSettings>(const AppSettings());

  static const UserProfile _placeholderUser = UserProfile(
    id: 'u-unknown',
    displayName: 'Socio guest',
    handle: 'guest',
  );

  UserProfile _currentUser = _placeholderUser;
  List<SocioSession> _sessions = const <SocioSession>[];
  List<InboxItem> _inbox = const <InboxItem>[];
  List<CallContact> _contacts = const <CallContact>[];
  List<BlockedAccount> _blocked = const <BlockedAccount>[];
  List<ReportReceipt> _reports = const <ReportReceipt>[];
  bool _isLoading = true;
  Object? _error;

  UserProfile get currentUser => _currentUser;
  AppSettings get settings => settingsNotifier.value;
  List<SocioSession> get sessions => List<SocioSession>.unmodifiable(_sessions);
  List<InboxItem> get inbox => List<InboxItem>.unmodifiable(_inbox);
  List<CallContact> get contacts => List<CallContact>.unmodifiable(_contacts);
  List<BlockedAccount> get blockedAccounts =>
      List<BlockedAccount>.unmodifiable(_blocked);
  List<ReportReceipt> get reportHistory =>
      List<ReportReceipt>.unmodifiable(_reports);
  bool get isLoading => _isLoading;
  Object? get error => _error;

  int get unreadInboxCount =>
      _inbox.where((InboxItem item) => !item.isRead).length;

  List<SocioSession> get liveSessions => _sessions
      .where((SocioSession session) => session.isLive && !session.isPrivateCall)
      .toList();

  List<SocioSession> get upcomingSessions => _sessions
      .where((SocioSession session) => session.isUpcoming)
      .toList()
    ..sort((SocioSession a, SocioSession b) {
      final DateTime? aStart = a.startsAt;
      final DateTime? bStart = b.startsAt;
      if (aStart == null || bStart == null) {
        return 0;
      }
      return aStart.compareTo(bStart);
    });

  List<SocioSession> get shows => _sessions
      .where((SocioSession session) =>
          session.kind == SessionKind.interactiveShow)
      .toList();

  SocioSession? sessionById(String sessionId) {
    for (final SocioSession session in _sessions) {
      if (session.id == sessionId) {
        return session;
      }
    }
    return null;
  }

  bool isBlocked(String userId) =>
      _blocked.any((BlockedAccount entry) => entry.userId == userId);

  /// Loads the signed-in user's world. Safe to call again to retry.
  Future<void> initialize() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final SocioBootstrap bootstrap = await repository.bootstrap();
      _currentUser = bootstrap.currentUser;
      _sessions = bootstrap.sessions;
      _inbox = bootstrap.inbox;
      _contacts = bootstrap.contacts;
      _blocked = bootstrap.blockedAccounts;
      settingsNotifier.value = bootstrap.settings;
      _isLoading = false;
      notifyListeners();
      await _loadReportHistory();
    } catch (error) {
      _error = error;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadReportHistory() async {
    try {
      _reports = await repository.reportHistory();
      notifyListeners();
    } catch (_) {
      // Report history is supportive, not essential; a failure here must not
      // block the rest of the app from loading.
    }
  }

  Future<void> refreshDiscovery() async {
    try {
      _sessions = await repository.discoverSessions();
      notifyListeners();
    } catch (error) {
      _error = error;
      notifyListeners();
    }
  }

  Future<void> refreshInbox() async {
    try {
      _inbox = await repository.inboxItems();
      notifyListeners();
    } catch (error) {
      _error = error;
      notifyListeners();
    }
  }

  Future<void> markInboxRead(String itemId) async {
    await repository.markInboxRead(itemId);
    _inbox = <InboxItem>[
      for (final InboxItem item in _inbox)
        if (item.id == itemId) item.copyWith(isRead: true) else item,
    ];
    notifyListeners();
  }

  /// Marks all inbox items read with one repository round trip and one rebuild.
  Future<void> markAllInboxRead() async {
    if (unreadInboxCount == 0) {
      return;
    }
    await repository.markAllInboxRead();
    _inbox = <InboxItem>[
      for (final InboxItem item in _inbox)
        item.isRead ? item : item.copyWith(isRead: true),
    ];
    notifyListeners();
  }

  /// Accepts or declines an invitation. Returns the updated item, or null when
  /// the repository rejected the request.
  Future<InboxItem?> respondToInvitation(
    String itemId, {
    required bool accept,
  }) async {
    try {
      final InboxItem updated = await repository.respondToInvitation(
        itemId,
        accept: accept,
      );
      _inbox = <InboxItem>[
        for (final InboxItem item in _inbox)
          if (item.id == itemId) updated else item,
      ];
      if (accept) {
        await refreshDiscovery();
      } else {
        notifyListeners();
      }
      return updated;
    } catch (_) {
      return null;
    }
  }

  Future<void> updateSettings(AppSettings next) async {
    settingsNotifier.value = next;
    notifyListeners();
    final AppSettings saved = await repository.saveSettings(next);
    settingsNotifier.value = saved;
    notifyListeners();
  }

  Future<void> updatePrivacy(PrivacySettings privacy) =>
      updateSettings(settings.copyWith(privacy: privacy));

  Future<void> updateAccessibility(AccessibilitySettings accessibility) =>
      updateSettings(settings.copyWith(accessibility: accessibility));

  Future<void> updateNotifications(NotificationSettings notifications) =>
      updateSettings(settings.copyWith(notifications: notifications));

  Future<void> setThemePreference(ThemePreference preference) =>
      updateSettings(settings.copyWith(themePreference: preference));

  Future<SocioSession> createSession(SessionDraft draft) async {
    final SocioSession created = await repository.createSession(draft);
    _sessions = <SocioSession>[created, ..._sessions];
    notifyListeners();
    return created;
  }

  Future<List<CallContact>> loadContacts() async {
    _contacts = await repository.callContacts();
    notifyListeners();
    return contacts;
  }

  Future<SocioSession> startPrivateCall({
    required List<UserProfile> invitees,
    required bool withVideo,
  }) async {
    final SocioSession call = await repository.startPrivateCall(
      invitees: invitees,
      withVideo: withVideo,
    );
    _sessions = <SocioSession>[call, ..._sessions];
    notifyListeners();
    return call;
  }

  Future<ReportReceipt> submitReport(ReportDraft draft) async {
    final ReportReceipt receipt = await repository.submitReport(draft);
    _reports = <ReportReceipt>[receipt, ..._reports];
    notifyListeners();
    return receipt;
  }

  Future<BlockedAccount> blockUser(UserProfile user, {String note = ''}) async {
    final BlockedAccount blocked =
        await repository.blockAccount(user, note: note);
    _blocked = <BlockedAccount>[
      blocked,
      ..._blocked.where((BlockedAccount entry) => entry.userId != user.id),
    ];
    _contacts = <CallContact>[
      ..._contacts.where((CallContact contact) => contact.user.id != user.id),
    ];
    notifyListeners();
    return blocked;
  }

  Future<void> unblockUser(String userId) async {
    await repository.unblockAccount(userId);
    _blocked = <BlockedAccount>[
      ..._blocked.where((BlockedAccount entry) => entry.userId != userId),
    ];
    notifyListeners();
  }

  @override
  void dispose() {
    settingsNotifier.dispose();
    super.dispose();
  }
}
