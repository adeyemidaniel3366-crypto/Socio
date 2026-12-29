import 'package:flutter/foundation.dart';

import '../core/errors/app_failure.dart';
import '../data/socio_repository.dart';
import '../domain/domain.dart';

/// Loads one room and runs its actions.
///
/// Every action returns the user-facing error message (or null on success) so
/// the calling screen can decide between a snack bar and an inline message.
/// State transitions stay in [SessionRoomState]; this class only moves data in
/// and out of the repository.
class SessionController extends ChangeNotifier {
  SessionController({
    required this.repository,
    required this.sessionId,
  });

  final SocioRepository repository;
  final String sessionId;

  AsyncValue<SessionRoomState> _state =
      const AsyncValue<SessionRoomState>.loading();
  bool _isBusy = false;
  String? _errorMessage;

  AsyncValue<SessionRoomState> get state => _state;
  SessionRoomState? get room => _state.value;
  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _state = const AsyncValue<SessionRoomState>.loading();
    _errorMessage = null;
    notifyListeners();
    try {
      _state = AsyncValue<SessionRoomState>.data(
        await repository.loadRoom(sessionId),
      );
    } catch (error) {
      _state = AsyncValue<SessionRoomState>.error(error);
    }
    notifyListeners();
  }

  Future<String?> join() =>
      _apply(() => repository.joinRoom(sessionId));

  Future<String?> requestToSpeak({String note = ''}) =>
      _apply(() => repository.requestToSpeak(sessionId, note: note));

  Future<String?> cancelRequest() =>
      _apply(() => repository.cancelSpeakingRequest(sessionId));

  Future<String?> reviewRequest(String requestId, {required bool approve}) =>
      _apply(
        () => repository.reviewSpeakingRequest(
          sessionId,
          requestId: requestId,
          approve: approve,
        ),
      );

  Future<String?> leaveStage() =>
      _apply(() => repository.leaveStage(sessionId));

  Future<String?> toggleMic() => _apply(() => repository.toggleMic(sessionId));

  Future<String?> toggleCamera() =>
      _apply(() => repository.toggleCamera(sessionId));

  Future<String?> setMuted(String userId, {required bool muted}) => _apply(
        () => repository.setParticipantMuted(
          sessionId,
          userId: userId,
          muted: muted,
        ),
      );

  Future<String?> removeFromStage(String userId) => _apply(
        () => repository.removeParticipantFromStage(
          sessionId,
          userId: userId,
        ),
      );

  Future<String?> sendMessage(String text) =>
      _apply(() => repository.sendMessage(sessionId, text));

  Future<String?> vote(String optionId) =>
      _apply(() => repository.voteInRound(sessionId, optionId: optionId));

  Future<String?> respond(String response) =>
      _apply(() => repository.respondToPrompt(sessionId, response));

  Future<String?> revealRound() =>
      _apply(() => repository.revealRound(sessionId));

  Future<String?> advanceRound() =>
      _apply(() => repository.advanceRound(sessionId));

  Future<String?> leave() => _apply(() => repository.leaveRoom(sessionId));

  Future<String?> endSession() =>
      _apply(() => repository.endSession(sessionId));

  /// Clears the last inline error, for example after a snack bar is dismissed.
  void clearError() {
    if (_errorMessage == null) {
      return;
    }
    _errorMessage = null;
    notifyListeners();
  }

  Future<String?> _apply(
    Future<SessionRoomState> Function() action,
  ) async {
    if (_isBusy) {
      return null;
    }
    _isBusy = true;
    notifyListeners();
    String? error;
    try {
      _state = AsyncValue<SessionRoomState>.data(await action());
    } on SocioRuleViolation catch (violation) {
      error = violation.message;
    } on AppFailure catch (failure) {
      error = failure.message;
    } catch (_) {
      error = 'Something went wrong. Please try again.';
    } finally {
      _isBusy = false;
      _errorMessage = error;
      notifyListeners();
    }
    return error;
  }
}
