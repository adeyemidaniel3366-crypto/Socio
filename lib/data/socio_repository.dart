import '../domain/domain.dart';

/// Everything the app needs to show its first frame.
class SocioBootstrap {
  const SocioBootstrap({
    required this.currentUser,
    required this.settings,
    required this.sessions,
    required this.inbox,
    required this.contacts,
    required this.blockedAccounts,
  });

  final UserProfile currentUser;
  final AppSettings settings;
  final List<SocioSession> sessions;
  final List<InboxItem> inbox;
  final List<CallContact> contacts;
  final List<BlockedAccount> blockedAccounts;
}

/// The data boundary for Socio.
///
/// The prototype ships an in-memory implementation, but every method is shaped
/// like a server call: asynchronous, permission-checked, and returning new
/// state rather than mutating what the UI already holds.
abstract class SocioRepository {
  // Bootstrap -------------------------------------------------------------
  Future<SocioBootstrap> bootstrap();

  // Discovery -------------------------------------------------------------
  Future<List<SocioSession>> discoverSessions({
    String query = '',
    SessionCategory? category,
    SessionKind? kind,
  });

  Future<SocioSession?> sessionById(String sessionId);

  Future<SocioSession> createSession(SessionDraft draft);

  // Rooms, shows and calls ------------------------------------------------
  Future<SessionRoomState> loadRoom(String sessionId);

  Future<SessionRoomState> requestToSpeak(String sessionId, {String note = ''});

  Future<SessionRoomState> cancelSpeakingRequest(String sessionId);

  Future<SessionRoomState> reviewSpeakingRequest(
    String sessionId, {
    required String requestId,
    required bool approve,
  });

  Future<SessionRoomState> setParticipantMuted(
    String sessionId, {
    required String userId,
    required bool muted,
  });

  Future<SessionRoomState> removeParticipantFromStage(
    String sessionId, {
    required String userId,
  });

  Future<SessionRoomState> leaveStage(String sessionId);

  Future<SessionRoomState> toggleMic(String sessionId);

  Future<SessionRoomState> toggleCamera(String sessionId);

  Future<SessionRoomState> sendMessage(String sessionId, String text);

  Future<SessionRoomState> joinRoom(String sessionId);

  Future<SessionRoomState> leaveRoom(String sessionId);

  Future<SessionRoomState> endSession(String sessionId);

  // Interactive rounds ----------------------------------------------------
  Future<SessionRoomState> voteInRound(
    String sessionId, {
    required String optionId,
  });

  Future<SessionRoomState> respondToPrompt(String sessionId, String response);

  Future<SessionRoomState> revealRound(String sessionId);

  Future<SessionRoomState> advanceRound(String sessionId);

  // Calls -----------------------------------------------------------------
  Future<List<CallContact>> callContacts();

  Future<SocioSession> startPrivateCall({
    required List<UserProfile> invitees,
    required bool withVideo,
  });

  // Inbox -----------------------------------------------------------------
  Future<List<InboxItem>> inboxItems();

  Future<InboxItem> respondToInvitation(
    String itemId, {
    required bool accept,
  });

  Future<void> markInboxRead(String itemId);

  /// Marks every inbox item as read in one repository operation.
  Future<void> markAllInboxRead();

  // Safety and settings ---------------------------------------------------
  Future<ReportReceipt> submitReport(ReportDraft draft);

  Future<List<ReportReceipt>> reportHistory();

  Future<BlockedAccount> blockAccount(UserProfile user, {String note = ''});

  Future<void> unblockAccount(String userId);

  Future<List<BlockedAccount>> blockedAccounts();

  Future<AppSettings> loadSettings();

  Future<AppSettings> saveSettings(AppSettings settings);
}
