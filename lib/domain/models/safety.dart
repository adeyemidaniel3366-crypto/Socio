import 'user_profile.dart';

/// Reasons someone can report content or behaviour.
enum ReportCategory {
  harassment,
  hateSpeech,
  sexualContent,
  spam,
  impersonation,
  selfHarm,
  other,
}

extension ReportCategoryX on ReportCategory {
  String get label {
    switch (this) {
      case ReportCategory.harassment:
        return 'Harassment or bullying';
      case ReportCategory.hateSpeech:
        return 'Hate speech';
      case ReportCategory.sexualContent:
        return 'Sexual or explicit content';
      case ReportCategory.spam:
        return 'Spam or a scam';
      case ReportCategory.impersonation:
        return 'Pretending to be someone else';
      case ReportCategory.selfHarm:
        return 'Someone at risk of harm';
      case ReportCategory.other:
        return 'Something else';
    }
  }

  String get guidance {
    switch (this) {
      case ReportCategory.harassment:
        return 'Targeted insults, threats, or repeated unwanted contact.';
      case ReportCategory.hateSpeech:
        return 'Attacks based on identity, including race, gender or religion.';
      case ReportCategory.sexualContent:
        return 'Explicit imagery or unwelcome sexual behaviour.';
      case ReportCategory.spam:
        return 'Advertising, phishing, or requests for money or credentials.';
      case ReportCategory.impersonation:
        return 'An account pretending to be a person or organisation.';
      case ReportCategory.selfHarm:
        return 'Someone describing immediate risk. Report so our team can help.';
      case ReportCategory.other:
        return 'Anything that breaks the community standards.';
    }
  }

  /// Urgent categories are surfaced with a clearer escalation note.
  bool get isUrgent =>
      this == ReportCategory.selfHarm || this == ReportCategory.harassment;
}

/// A report the user is about to send.
class ReportDraft {
  const ReportDraft({
    required this.reportedUser,
    required this.category,
    this.sessionId,
    this.details = '',
    this.includeContext = true,
  });

  final UserProfile reportedUser;
  final ReportCategory category;
  final String? sessionId;
  final String details;

  /// Whether the last 2 minutes of room context may be attached.
  final bool includeContext;

  ReportDraft copyWith({
    ReportCategory? category,
    String? details,
    bool? includeContext,
  }) {
    return ReportDraft(
      reportedUser: reportedUser,
      category: category ?? this.category,
      sessionId: sessionId,
      details: details ?? this.details,
      includeContext: includeContext ?? this.includeContext,
    );
  }
}

/// Confirmation returned after a report is accepted.
class ReportReceipt {
  const ReportReceipt({
    required this.reference,
    required this.category,
    required this.submittedAt,
    required this.reportedUserName,
  });

  final String reference;
  final ReportCategory category;
  final DateTime submittedAt;
  final String reportedUserName;
}

/// An account the user has blocked.
class BlockedAccount {
  const BlockedAccount({
    required this.userId,
    required this.displayName,
    required this.handle,
    required this.blockedAt,
    this.note = '',
  });

  final String userId;
  final String displayName;
  final String handle;
  final DateTime blockedAt;
  final String note;
}
