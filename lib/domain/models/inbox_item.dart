/// What kind of activity an inbox entry describes.
enum InboxItemKind { invitation, speakingApproval, reminder, hostUpdate, safety }

extension InboxItemKindX on InboxItemKind {
  String get label {
    switch (this) {
      case InboxItemKind.invitation:
        return 'Invitation';
      case InboxItemKind.speakingApproval:
        return 'Speaking request';
      case InboxItemKind.reminder:
        return 'Reminder';
      case InboxItemKind.hostUpdate:
        return 'From a host';
      case InboxItemKind.safety:
        return 'Safety';
    }
  }
}

/// An invitation, speaking approval, reminder or safety notice.
class InboxItem {
  const InboxItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.createdAt,
    this.sessionId,
    this.actorName,
    this.isRead = false,
    this.isActionable = false,
  });

  final String id;
  final InboxItemKind kind;
  final String title;
  final String body;
  final DateTime createdAt;

  /// Session the entry refers to, when there is one.
  final String? sessionId;
  final String? actorName;
  final bool isRead;

  /// Invitations can be accepted or declined from the inbox.
  final bool isActionable;

  InboxItem copyWith({bool? isRead}) {
    return InboxItem(
      id: id,
      kind: kind,
      title: title,
      body: body,
      createdAt: createdAt,
      sessionId: sessionId,
      actorName: actorName,
      isRead: isRead ?? this.isRead,
      isActionable: isActionable,
    );
  }
}
