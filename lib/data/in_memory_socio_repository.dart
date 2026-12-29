import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/errors/app_failure.dart';
import '../domain/domain.dart';
import 'seed/socio_seed.dart';
import 'socio_repository.dart';

/// A complete, deterministic stand-in for the Socio backend.
///
/// It keeps sessions, rooms, inbox items, blocks and reports in memory, applies
/// the same permission rules a server would, and simulates network latency so
/// loading and error states are exercised during development.
class InMemorySocioRepository implements SocioRepository {
  InMemorySocioRepository({
    this.latency = const Duration(milliseconds: 240),
    DateTime Function()? clock,
    this.preferences,
  }) : _clock = clock ?? DateTime.now {
    final DateTime now = _clock();
    _sessions = <String, SocioSession>{
      for (final SocioSession session in SocioSeed.sessions(now))
        session.id: session,
    };
    _inbox = SocioSeed.inbox(now);
    _contacts = SocioSeed.contacts();
  }

  /// Simulated round-trip time. Set to [Duration.zero] in tests.
  final Duration latency;
  final DateTime Function() _clock;
  final SharedPreferences? preferences;

  static const String _settingsKey = 'socio.app_settings.v1';

  late final Map<String, SocioSession> _sessions;
  final Map<String, SessionRoomState> _rooms = <String, SessionRoomState>{};
  late final List<InboxItem> _inbox;
  late final List<CallContact> _contacts;
  final List<BlockedAccount> _blocked = <BlockedAccount>[];
  final List<ReportReceipt> _reports = <ReportReceipt>[];
  AppSettings _settings = const AppSettings();
  int _sequence = 0;

  UserProfile get _me => SocioSeed.currentUser;

  DateTime _now() => _clock();

  Future<void> _wait() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
  }

  String _nextId(String prefix) => '$prefix-${++_sequence}';

  @override
  Future<SocioBootstrap> bootstrap() async {
    await _wait();
    _settings = _readPersistedSettings();
    return SocioBootstrap(
      currentUser: _me,
      settings: _settings,
      sessions: List<SocioSession>.unmodifiable(_sessions.values),
      inbox: List<InboxItem>.unmodifiable(_inbox),
      contacts: List<CallContact>.unmodifiable(_contacts),
      blockedAccounts: List<BlockedAccount>.unmodifiable(_blocked),
    );
  }

  @override
  Future<List<SocioSession>> discoverSessions({
    String query = '',
    SessionCategory? category,
    SessionKind? kind,
  }) async {
    await _wait();
    Iterable<SocioSession> results = _sessions.values.where(
      (SocioSession session) =>
          session.isDiscoverable &&
          session.kind != SessionKind.privateCall &&
          session.status != SessionStatus.ended,
    );

    if (category != null) {
      results = results.where(
        (SocioSession session) => session.category == category,
      );
    }
    if (kind != null) {
      results = results.where((SocioSession session) => session.kind == kind);
    }

    final String needle = query.trim().toLowerCase();
    if (needle.isNotEmpty) {
      results = results.where((SocioSession session) {
        return session.title.toLowerCase().contains(needle) ||
            session.summary.toLowerCase().contains(needle) ||
            session.host.displayName.toLowerCase().contains(needle) ||
            session.host.handle.toLowerCase().contains(needle) ||
            session.category.label.toLowerCase().contains(needle);
      });
    }

    final List<SocioSession> sorted = results.toList()
      ..sort((SocioSession a, SocioSession b) {
        if (a.isLive != b.isLive) {
          return a.isLive ? -1 : 1;
        }
        final DateTime? aStart = a.startsAt;
        final DateTime? bStart = b.startsAt;
        if (aStart == null && bStart == null) {
          return a.title.compareTo(b.title);
        }
        if (aStart == null) {
          return -1;
        }
        if (bStart == null) {
          return 1;
        }
        return aStart.compareTo(bStart);
      });
    return sorted;
  }

  @override
  Future<SocioSession?> sessionById(String sessionId) async {
    await _wait();
    return _sessions[sessionId];
  }

  @override
  Future<SocioSession> createSession(SessionDraft draft) async {
    await _wait();
    final String title = draft.title.trim();
    if (title.length < 4) {
      throw const AppFailure(
        'Give your session a title of at least four characters.',
        code: 'validation',
        isRetryable: false,
      );
    }
    final bool isShow = draft.kind == SessionKind.interactiveShow;
    final ShowFormat? format = isShow ? draft.showFormat : null;
    if (isShow && format == null) {
      throw const AppFailure(
        'Choose a format for your show.',
        code: 'validation',
        isRetryable: false,
      );
    }

    final SocioSession session = SocioSession(
      id: _nextId('s-created'),
      title: title,
      summary: draft.summary.trim().isEmpty
          ? 'A new ${draft.kind.label.toLowerCase()} hosted by ${_me.displayName}.'
          : draft.summary.trim(),
      kind: draft.kind,
      category: draft.category,
      visibility: draft.visibility,
      status: SessionStatus.live,
      host: _me,
      audienceCount: 1,
      durationMinutes: 45,
      rules: draft.rules.isEmpty ? SessionDraft.defaultRules : draft.rules,
      showFormat: format,
      roundCount: format == null ? 0 : SocioSeed.roundsFor(format).length,
      isJoined: true,
      audioOnly: draft.audioOnly,
    );

    _sessions[session.id] = session;
    _rooms[session.id] = SocioSeed.freshRoom(
      session: session,
      me: _me,
      now: _now(),
    );
    return session;
  }

  // Rooms -----------------------------------------------------------------

  @override
  Future<SessionRoomState> loadRoom(String sessionId) async {
    await _wait();
    final SessionRoomState room = _ensureJoined(_requireRoom(sessionId));
    _markSessionJoined(sessionId);
    return room;
  }

  @override
  Future<SessionRoomState> joinRoom(String sessionId) async {
    await _wait();
    final SessionRoomState room = _ensureJoined(_requireRoom(sessionId));
    _markSessionJoined(sessionId);
    return room;
  }

  @override
  Future<SessionRoomState> requestToSpeak(
    String sessionId, {
    String note = '',
  }) async {
    await _wait();
    final SessionRoomState room = _requireRoom(sessionId);
    return _storeRoom(
      room.requestToSpeak(
        requestId: _nextId('req'),
        now: _now(),
        note: note,
      ),
    );
  }

  @override
  Future<SessionRoomState> cancelSpeakingRequest(String sessionId) async {
    await _wait();
    final SessionRoomState room = _requireRoom(sessionId);
    return _storeRoom(room.withdrawRequest(now: _now()));
  }

  @override
  Future<SessionRoomState> reviewSpeakingRequest(
    String sessionId, {
    required String requestId,
    required bool approve,
  }) async {
    await _wait();
    final SessionRoomState room = _requireRoom(sessionId);
    return _storeRoom(
      room.reviewRequest(
        requestId: requestId,
        approve: approve,
        now: _now(),
      ),
    );
  }

  @override
  Future<SessionRoomState> setParticipantMuted(
    String sessionId, {
    required String userId,
    required bool muted,
  }) async {
    await _wait();
    final SessionRoomState room = _requireRoom(sessionId);
    return _storeRoom(
      room.setMuted(userId: userId, muted: muted, now: _now()),
    );
  }

  @override
  Future<SessionRoomState> removeParticipantFromStage(
    String sessionId, {
    required String userId,
  }) async {
    await _wait();
    final SessionRoomState room = _requireRoom(sessionId);
    return _storeRoom(room.removeFromStage(userId: userId, now: _now()));
  }

  @override
  Future<SessionRoomState> leaveStage(String sessionId) async {
    await _wait();
    final SessionRoomState room = _requireRoom(sessionId);
    return _storeRoom(room.leaveStage(now: _now()));
  }

  @override
  Future<SessionRoomState> toggleMic(String sessionId) async {
    await _wait();
    final SessionRoomState room = _requireRoom(sessionId);
    return _storeRoom(room.toggleMic());
  }

  @override
  Future<SessionRoomState> toggleCamera(String sessionId) async {
    await _wait();
    final SessionRoomState room = _requireRoom(sessionId);
    return _storeRoom(room.toggleCamera());
  }

  @override
  Future<SessionRoomState> sendMessage(String sessionId, String text) async {
    await _wait();
    final SessionRoomState room = _requireRoom(sessionId);
    return _storeRoom(room.addMessage(text, now: _now()));
  }

  @override
  Future<SessionRoomState> leaveRoom(String sessionId) async {
    await _wait();
    final SessionRoomState room = _requireRoom(sessionId);
    return _storeRoom(room.end(now: _now(), byHost: false));
  }

  @override
  Future<SessionRoomState> endSession(String sessionId) async {
    await _wait();
    final SessionRoomState room = _requireRoom(sessionId);
    if (room.session.host.id != _me.id) {
      throw const AppFailure(
        'Only the host can end this session for everyone.',
        code: 'forbidden',
        isRetryable: false,
      );
    }
    final SocioSession session = room.session.copyWith(
      status: SessionStatus.ended,
      audienceCount: 0,
      isJoined: false,
    );
    _sessions[session.id] = session;
    return _storeRoom(
      room.copyWith(session: session).end(now: _now(), byHost: true),
    );
  }

  // Interactive rounds ----------------------------------------------------

  @override
  Future<SessionRoomState> voteInRound(
    String sessionId, {
    required String optionId,
  }) async {
    await _wait();
    final SessionRoomState room = _requireRoom(sessionId);
    return _storeRoom(room.vote(optionId));
  }

  @override
  Future<SessionRoomState> respondToPrompt(
    String sessionId,
    String response,
  ) async {
    await _wait();
    final SessionRoomState room = _requireRoom(sessionId);
    return _storeRoom(room.respond(response));
  }

  @override
  Future<SessionRoomState> revealRound(String sessionId) async {
    await _wait();
    final SessionRoomState room = _requireRoom(sessionId);
    return _storeRoom(room.revealRound());
  }

  @override
  Future<SessionRoomState> advanceRound(String sessionId) async {
    await _wait();
    final SessionRoomState room = _requireRoom(sessionId);
    return _storeRoom(room.nextRound());
  }

  // Calls -----------------------------------------------------------------

  @override
  Future<List<CallContact>> callContacts() async {
    await _wait();
    return List<CallContact>.unmodifiable(_contacts);
  }

  @override
  Future<SocioSession> startPrivateCall({
    required List<UserProfile> invitees,
    required bool withVideo,
  }) async {
    await _wait();
    final DateTime now = _now();
    final String title = invitees.isEmpty
        ? 'Private call'
        : invitees.length == 1
            ? 'Call with ${invitees.first.firstName}'
            : 'Call with ${invitees.first.firstName} +${invitees.length - 1}';
    final SocioSession session = SocioSession(
      id: _nextId('s-call'),
      title: title,
      summary: 'Private call for ${invitees.length + 1} people. Not listed '
          'anywhere and never visible in Discover.',
      kind: SessionKind.privateCall,
      category: SessionCategory.talk,
      visibility: SessionVisibility.private,
      status: SessionStatus.live,
      host: _me,
      audienceCount: invitees.length + 1,
      durationMinutes: 30,
      audioOnly: !withVideo,
      isJoined: true,
    );
    _sessions[session.id] = session;
    _rooms[session.id] = SessionRoomState(
      session: session,
      myUserId: _me.id,
      participants: <Participant>[
        Participant(
          user: _me,
          role: ParticipantRole.host,
          isOnStage: true,
          isCameraOn: withVideo,
        ),
        for (final UserProfile invitee in invitees)
          Participant(
            user: invitee,
            role: ParticipantRole.speaker,
            isOnStage: true,
            isCameraOn: withVideo,
          ),
      ],
      myRole: ParticipantRole.host,
      isMicMuted: false,
      isCameraOn: withVideo,
      callStartedAt: now,
      messages: <ChatMessage>[
        ChatMessage(
          id: 'call-welcome',
          text: 'Call started. Only the people invited can join.',
          sentAt: now,
          isSystem: true,
        ),
      ],
    );
    return session;
  }

  // Inbox -----------------------------------------------------------------

  @override
  Future<List<InboxItem>> inboxItems() async {
    await _wait();
    return List<InboxItem>.unmodifiable(_inbox);
  }

  @override
  Future<InboxItem> respondToInvitation(
    String itemId, {
    required bool accept,
  }) async {
    await _wait();
    final int index =
        _inbox.indexWhere((InboxItem item) => item.id == itemId);
    if (index < 0) {
      throw const AppFailure(
        'That invitation is no longer available.',
        code: 'not-found',
        isRetryable: false,
      );
    }
    final InboxItem item = _inbox[index];
    if (!item.isActionable) {
      throw const AppFailure(
        'This item does not need a response.',
        code: 'validation',
        isRetryable: false,
      );
    }
    final String? sessionId = item.sessionId;
    if (accept && sessionId != null) {
      _rooms[sessionId] = _ensureJoined(_requireRoom(sessionId));
      _markSessionJoined(sessionId);
    }
    final InboxItem updated = item.copyWith(isRead: true);
    _inbox[index] = updated;
    return updated;
  }

  @override
  Future<void> markInboxRead(String itemId) async {
    await _wait();
    final int index =
        _inbox.indexWhere((InboxItem item) => item.id == itemId);
    if (index >= 0) {
      _inbox[index] = _inbox[index].copyWith(isRead: true);
    }
  }

  @override
  Future<void> markAllInboxRead() async {
    await _wait();
    for (int index = 0; index < _inbox.length; index++) {
      if (!_inbox[index].isRead) {
        _inbox[index] = _inbox[index].copyWith(isRead: true);
      }
    }
  }

  // Safety ----------------------------------------------------------------

  @override
  Future<ReportReceipt> submitReport(ReportDraft draft) async {
    await _wait();
    if (draft.category == ReportCategory.other &&
        draft.details.trim().isEmpty) {
      throw const AppFailure(
        'Tell us a little about what happened so we can review it.',
        code: 'validation',
        isRetryable: false,
      );
    }
    final ReportReceipt receipt = ReportReceipt(
      reference: 'SR-${2400 + _reports.length}',
      category: draft.category,
      submittedAt: _now(),
      reportedUserName: draft.reportedUser.displayName,
    );
    _reports.insert(0, receipt);
    return receipt;
  }

  @override
  Future<List<ReportReceipt>> reportHistory() async {
    await _wait();
    return List<ReportReceipt>.unmodifiable(_reports);
  }

  @override
  Future<BlockedAccount> blockAccount(
    UserProfile user, {
    String note = '',
  }) async {
    await _wait();
    final bool alreadyBlocked =
        _blocked.any((BlockedAccount entry) => entry.userId == user.id);
    if (!alreadyBlocked) {
      _blocked.add(
        BlockedAccount(
          userId: user.id,
          displayName: user.displayName,
          handle: user.handle,
          blockedAt: _now(),
          note: note,
        ),
      );
    }
    _contacts.removeWhere((CallContact contact) => contact.user.id == user.id);
    return _blocked.firstWhere(
      (BlockedAccount entry) => entry.userId == user.id,
    );
  }

  @override
  Future<void> unblockAccount(String userId) async {
    await _wait();
    _blocked.removeWhere((BlockedAccount entry) => entry.userId == userId);
  }

  @override
  Future<List<BlockedAccount>> blockedAccounts() async {
    await _wait();
    return List<BlockedAccount>.unmodifiable(_blocked);
  }

  // Settings --------------------------------------------------------------

  @override
  Future<AppSettings> loadSettings() async {
    await _wait();
    _settings = _readPersistedSettings();
    return _settings;
  }

  @override
  Future<AppSettings> saveSettings(AppSettings settings) async {
    await _wait();
    _settings = settings;
    await preferences?.setString(_settingsKey, _encodeSettings(settings));
    return _settings;
  }

  AppSettings _readPersistedSettings() {
    final String? raw = preferences?.getString(_settingsKey);
    if (raw == null || raw.isEmpty) return _settings;
    try {
      final Map<String, dynamic> data =
          Map<String, dynamic>.from(jsonDecode(raw) as Map);
      return AppSettings(
        themePreference: ThemePreference.values.byName(
          data['theme'] as String? ?? 'system',
        ),
        privacy: PrivacySettings(
          profileVisibility: ProfileVisibility.values.byName(
            (data['profileVisibility'] as String?) ?? 'everyone',
          ),
          allowInvites: data['allowInvites'] as bool? ?? true,
          showActivityStatus: data['showActivityStatus'] as bool? ?? true,
          appearInDiscovery: data['appearInDiscovery'] as bool? ?? true,
          allowSpeakingRequests: data['allowSpeakingRequests'] as bool? ?? true,
        ),
        accessibility: AccessibilitySettings(
          captionsEnabled: data['captionsEnabled'] as bool? ?? true,
          reduceMotion: data['reduceMotion'] as bool? ?? false,
          largerText: data['largerText'] as bool? ?? false,
          highContrast: data['highContrast'] as bool? ?? false,
        ),
        notifications: NotificationSettings(
          invites: data['notificationInvites'] as bool? ?? true,
          sessionReminders: data['sessionReminders'] as bool? ?? true,
          speakingApprovals: data['speakingApprovals'] as bool? ?? true,
        ),
      );
    } on FormatException {
      return const AppSettings();
    } on ArgumentError {
      return const AppSettings();
    } catch (_) {
      return const AppSettings();
    }
  }

  String _encodeSettings(AppSettings settings) => jsonEncode(<String, Object>{
    'theme': settings.themePreference.name,
    'profileVisibility': settings.privacy.profileVisibility.name,
    'allowInvites': settings.privacy.allowInvites,
    'showActivityStatus': settings.privacy.showActivityStatus,
    'appearInDiscovery': settings.privacy.appearInDiscovery,
    'allowSpeakingRequests': settings.privacy.allowSpeakingRequests,
    'captionsEnabled': settings.accessibility.captionsEnabled,
    'reduceMotion': settings.accessibility.reduceMotion,
    'largerText': settings.accessibility.largerText,
    'highContrast': settings.accessibility.highContrast,
    'notificationInvites': settings.notifications.invites,
    'sessionReminders': settings.notifications.sessionReminders,
    'speakingApprovals': settings.notifications.speakingApprovals,
  });

  // Internals -------------------------------------------------------------

  SocioSession _sessionOrThrow(String sessionId) {
    final SocioSession? session = _sessions[sessionId];
    if (session == null) {
      throw const AppFailure(
        'That session is no longer available.',
        code: 'not-found',
        isRetryable: false,
      );
    }
    return session;
  }

  SessionRoomState _requireRoom(String sessionId) {
    final SessionRoomState? existing = _rooms[sessionId];
    if (existing != null) {
      return existing;
    }
    final SocioSession session = _sessionOrThrow(sessionId);
    final SessionRoomState room = SocioSeed.roomFor(
      session: session,
      me: _me,
      now: _now(),
    );
    _rooms[sessionId] = room;
    return room;
  }

  SessionRoomState _ensureJoined(SessionRoomState room) {
    if (room.me != null) {
      return room;
    }
    final bool hosting = room.session.host.id == _me.id;
    final SessionRoomState updated = room.joinedAs(
      Participant(
        user: _me,
        role: hosting ? ParticipantRole.host : ParticipantRole.listener,
        isOnStage: hosting,
        isMuted: !hosting,
        isCameraOn: hosting && !room.session.audioOnly,
      ),
    );
    _rooms[updated.session.id] = updated;
    return updated;
  }

  SessionRoomState _storeRoom(SessionRoomState room) {
    _rooms[room.session.id] = room;
    return room;
  }

  void _markSessionJoined(String sessionId) {
    final SocioSession? session = _sessions[sessionId];
    if (session != null && !session.isJoined) {
      _sessions[sessionId] = session.copyWith(isJoined: true);
    }
  }
}
