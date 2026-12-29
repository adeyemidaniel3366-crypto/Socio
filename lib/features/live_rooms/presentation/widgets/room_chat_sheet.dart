import 'package:material_ui/material_ui.dart';

import '../../../../app/session_controller.dart';
import '../../../../app/theme/socio_theme.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../../core/widgets/socio_surfaces.dart';
import '../../../../domain/domain.dart';

/// In-session text chat.
///
/// Chat is deliberately secondary to the room itself: it lives in a sheet, it
/// carries no read receipts, and system messages make moderation actions
/// visible to everyone.
class RoomChatSheet extends StatefulWidget {
  const RoomChatSheet({
    super.key,
    required this.controller,
    required this.now,
  });

  final SessionController controller;
  final DateTime now;

  @override
  State<RoomChatSheet> createState() => _RoomChatSheetState();
}

class _RoomChatSheetState extends State<RoomChatSheet> {
  final TextEditingController _input = TextEditingController();
  String? _error;
  bool _sending = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final String text = _input.text.trim();
    if (text.isEmpty || _sending) {
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    final String? error = await widget.controller.sendMessage(text);
    if (!mounted) {
      return;
    }
    setState(() {
      _sending = false;
      _error = error;
    });
    if (error == null) {
      _input.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (BuildContext context, Widget? _) {
        final SessionRoomState? room = widget.controller.room;
        if (room == null) {
          return const SizedBox(
            height: 240,
            child: SocioLoading(message: 'Opening chat…'),
          );
        }
        final List<ChatMessage> messages = room.messages.reversed.toList();

        return Padding(
          padding: const EdgeInsets.fromLTRB(
            SocioSpace.md,
            0,
            SocioSpace.md,
            SocioSpace.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text('Room chat', style: theme.textTheme.titleLarge),
                  ),
                  SocioPill(
                    label: 'Keep it kind',
                    icon: Icons.favorite_outline_rounded,
                    dense: true,
                  ),
                ],
              ),
              const SizedBox(height: SocioSpace.sm),
              SizedBox(
                height: 300,
                child: messages.isEmpty
                    ? const SocioEmptyView(
                        icon: Icons.chat_bubble_outline_rounded,
                        title: 'No messages yet',
                        message: 'Say hello, or ask a question about the topic.',
                      )
                    : ListView.separated(
                        reverse: true,
                        itemCount: messages.length,
                        separatorBuilder: (BuildContext context, int index) =>
                            const SizedBox(height: SocioSpace.xs),
                        itemBuilder: (BuildContext context, int index) =>
                            _MessageBubble(message: messages[index]),
                      ),
              ),
              if (_error != null) ...<Widget>[
                const SizedBox(height: SocioSpace.xs),
                Text(
                  _error!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: SocioSpace.xs),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _input,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (String value) => _send(),
                      maxLength: 240,
                      decoration: InputDecoration(
                        hintText: 'Message the room',
                        counterText: '',
                        filled: true,
                        fillColor: theme.colorScheme.surfaceContainerHighest,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: SocioSpace.md,
                          vertical: SocioSpace.sm,
                        ),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(SocioRadii.pill),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: SocioSpace.xs),
                  IconButton.filled(
                    tooltip: 'Send message',
                    onPressed: _sending ? null : _send,
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    if (message.isSystem) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: SocioSpace.xxs),
          child: Text(
            message.text,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      );
    }

    final bool mine = message.isMine;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 280),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: SocioSpace.sm,
            vertical: SocioSpace.xs,
          ),
          decoration: BoxDecoration(
            color: mine
                ? theme.colorScheme.primaryContainer
                : theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(mine ? 16 : 4),
              bottomRight: Radius.circular(mine ? 4 : 16),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (!mine && message.authorName != null)
                Text(
                  message.authorName!,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              Text(
                message.text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: mine
                      ? theme.colorScheme.onPrimaryContainer
                      : theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
