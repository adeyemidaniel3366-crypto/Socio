/// An in-session message.
///
/// System messages come from Socio itself ("Amara joined the stage"), while
/// person messages come from participants. Conversation content is never
/// written to analytics or logs.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.sentAt,
    this.authorName,
    this.isSystem = false,
    this.isMine = false,
  });

  final String id;
  final String text;
  final DateTime sentAt;

  /// Null for system messages.
  final String? authorName;
  final bool isSystem;
  final bool isMine;

  ChatMessage copyWith({bool? isMine}) {
    return ChatMessage(
      id: id,
      text: text,
      sentAt: sentAt,
      authorName: authorName,
      isSystem: isSystem,
      isMine: isMine ?? this.isMine,
    );
  }
}
