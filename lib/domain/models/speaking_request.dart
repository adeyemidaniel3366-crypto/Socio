import 'user_profile.dart';

/// Where a speaking request is in its lifecycle.
///
/// `none` is only used for the current user's own indicator ("you have not
/// asked to speak"); stored requests are always pending, approved, declined
/// or withdrawn.
enum SpeakingRequestStatus { none, pending, approved, declined, withdrawn }

extension SpeakingRequestStatusX on SpeakingRequestStatus {
  String get label {
    switch (this) {
      case SpeakingRequestStatus.none:
        return 'Not requested';
      case SpeakingRequestStatus.pending:
        return 'Waiting for host';
      case SpeakingRequestStatus.approved:
        return 'Approved';
      case SpeakingRequestStatus.declined:
        return 'Declined';
      case SpeakingRequestStatus.withdrawn:
        return 'Withdrawn';
    }
  }

  bool get isOpen =>
      this == SpeakingRequestStatus.pending || this == SpeakingRequestStatus.none;
}

/// An audience member asking the host for a turn on stage.
///
/// A listener can never speak until the host approves the request; this is the
/// product rule that keeps live rooms safe and is enforced here in the domain
/// layer (and, in production, on the server).
class SpeakingRequest {
  const SpeakingRequest({
    required this.id,
    required this.user,
    required this.requestedAt,
    this.note = '',
    this.status = SpeakingRequestStatus.pending,
  });

  final String id;
  final UserProfile user;
  final DateTime requestedAt;

  /// Optional message explaining what the person wants to say.
  final String note;
  final SpeakingRequestStatus status;

  SpeakingRequest copyWith({SpeakingRequestStatus? status}) {
    return SpeakingRequest(
      id: id,
      user: user,
      requestedAt: requestedAt,
      note: note,
      status: status ?? this.status,
    );
  }
}
