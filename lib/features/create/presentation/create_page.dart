import 'package:material_ui/material_ui.dart';

import '../../../app/app_controller.dart';
import '../../../app/routing/socio_routes.dart';
import '../../../app/socio_scope.dart';
import '../../../app/theme/socio_theme.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/widgets/avatar_bubble.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/socio_button.dart';
import '../../../core/widgets/socio_choice_row.dart';
import '../../../core/widgets/socio_surfaces.dart';
import '../../../domain/domain.dart';

/// Create: start a private call, a live room or an interactive show.
class CreatePage extends StatefulWidget {
  const CreatePage({super.key});

  @override
  State<CreatePage> createState() => _CreatePageState();
}

class _CreatePageState extends State<CreatePage> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _summary = TextEditingController();

  SessionKind? _kind = SessionKind.liveRoom;
  SessionCategory _category = SessionCategory.talk;
  SessionVisibility _visibility = SessionVisibility.public;
  ShowFormat _showFormat = ShowFormat.bigQuestion;
  bool _audioOnly = false;
  bool _withVideo = true;
  final Set<String> _invitees = <String>{};
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _summary.dispose();
    super.dispose();
  }

  void _selectKind(SessionKind kind) {
    setState(() {
      _kind = kind;
      _error = null;
      if (kind == SessionKind.privateCall) {
        _visibility = SessionVisibility.private;
      } else if (_visibility == SessionVisibility.private) {
        _visibility = SessionVisibility.public;
      }
    });
  }

  Future<void> _submit() async {
    final SessionKind? kind = _kind;
    if (kind == null) {
      return;
    }
    final AppController app = SocioScope.read(context);
    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      if (kind == SessionKind.privateCall) {
        final List<UserProfile> invitees = app.contacts
            .where((CallContact contact) =>
                _invitees.contains(contact.user.id))
            .map((CallContact contact) => contact.user)
            .toList();
        final SocioSession call = await app.startPrivateCall(
          invitees: invitees,
          withVideo: _withVideo,
        );
        if (!mounted) {
          return;
        }
        setState(() {
          _busy = false;
        });
        await SocioRoutes.openCall(context, call.id);
        return;
      }

      final SocioSession session = await app.createSession(
        SessionDraft(
          title: _title.text,
          summary: _summary.text,
          kind: kind,
          category: _category,
          visibility: _visibility,
          showFormat: kind == SessionKind.interactiveShow ? _showFormat : null,
          audioOnly: _audioOnly,
        ),
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _busy = false;
      });
      _title.clear();
      _summary.clear();
      showSocioSnack(context, '“${session.title}” is live.');
      if (session.kind == SessionKind.interactiveShow) {
        await SocioRoutes.openShow(context, session.id);
      } else {
        await SocioRoutes.openLiveRoom(context, session.id);
      }
    } on AppFailure catch (failure) {
      if (!mounted) {
        return;
      }
      setState(() {
        _busy = false;
        _error = failure.message;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _busy = false;
        _error = 'We could not start that. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppController app = SocioScope.of(context);
    final ThemeData theme = Theme.of(context);
    final bool isCall = _kind == SessionKind.privateCall;

    return ListView(
      padding: EdgeInsets.zero,
      children: <Widget>[
        const SocioPageHeader(
          title: 'Create',
          subtitle: 'Open a room, run a show, or call someone.',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: SocioSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (final SessionKind kind in SessionKind.values) ...<Widget>[
                _KindCard(
                  kind: kind,
                  selected: _kind == kind,
                  onTap: () => _selectKind(kind),
                ),
                const SizedBox(height: SocioSpace.xs),
              ],
              const SizedBox(height: SocioSpace.sm),
              if (isCall)
                _CallComposer(
                  contacts: app.contacts,
                  invitees: _invitees,
                  withVideo: _withVideo,
                  onToggleInvitee: (String id) => setState(() {
                    if (_invitees.contains(id)) {
                      _invitees.remove(id);
                    } else {
                      _invitees.add(id);
                    }
                  }),
                  onVideoChanged: (bool value) => setState(() {
                    _withVideo = value;
                  }),
                  onStart: _busy ? null : _submit,
                  busy: _busy,
                  error: _error,
                )
              else
                _SessionComposer(
                  kind: _kind ?? SessionKind.liveRoom,
                  titleController: _title,
                  summaryController: _summary,
                  category: _category,
                  visibility: _visibility,
                  showFormat: _showFormat,
                  audioOnly: _audioOnly,
                  busy: _busy,
                  error: _error,
                  onCategoryChanged: (SessionCategory value) =>
                      setState(() => _category = value),
                  onVisibilityChanged: (SessionVisibility value) =>
                      setState(() => _visibility = value),
                  onShowFormatChanged: (ShowFormat value) =>
                      setState(() => _showFormat = value),
                  onAudioOnlyChanged: (bool value) =>
                      setState(() => _audioOnly = value),
                  onSubmit: _busy ? null : _submit,
                ),
              const SizedBox(height: SocioSpace.lg),
              Text(
                'Hosts can approve speakers, mute or remove anyone on stage, '
                'and end the session at any time.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: SocioSpace.xxl),
            ],
          ),
        ),
      ],
    );
  }
}

class _KindCard extends StatelessWidget {
  const _KindCard({
    required this.kind,
    required this.selected,
    required this.onTap,
  });

  final SessionKind kind;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final IconData icon = switch (kind) {
      SessionKind.privateCall => Icons.videocam_rounded,
      SessionKind.liveRoom => Icons.graphic_eq_rounded,
      SessionKind.interactiveShow => Icons.auto_awesome_rounded,
    };
    final String description = switch (kind) {
      SessionKind.privateCall =>
        'One-to-one or a small group. Never listed publicly.',
      SessionKind.liveRoom =>
        'A topic, a stage and an audience. You approve who speaks.',
      SessionKind.interactiveShow =>
        'Polls, quizzes and prompts with a room that takes part.',
    };

    return SocioCard(
      onTap: onTap,
      color: selected
          ? theme.colorScheme.primaryContainer
          : theme.colorScheme.surfaceContainerLow,
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: selected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(SocioRadii.control),
            ),
            child: Icon(
              icon,
              color: selected
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: SocioSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(kind.label, style: theme.textTheme.titleSmall),
                Text(
                  description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: selected
                        ? theme.colorScheme.onPrimaryContainer
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            selected
                ? Icons.check_circle_rounded
                : Icons.circle_outlined,
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.outline,
          ),
        ],
      ),
    );
  }
}

class _SessionComposer extends StatelessWidget {
  const _SessionComposer({
    required this.kind,
    required this.titleController,
    required this.summaryController,
    required this.category,
    required this.visibility,
    required this.showFormat,
    required this.audioOnly,
    required this.busy,
    required this.error,
    required this.onCategoryChanged,
    required this.onVisibilityChanged,
    required this.onShowFormatChanged,
    required this.onAudioOnlyChanged,
    required this.onSubmit,
  });

  final SessionKind kind;
  final TextEditingController titleController;
  final TextEditingController summaryController;
  final SessionCategory category;
  final SessionVisibility visibility;
  final ShowFormat showFormat;
  final bool audioOnly;
  final bool busy;
  final String? error;
  final ValueChanged<SessionCategory> onCategoryChanged;
  final ValueChanged<SessionVisibility> onVisibilityChanged;
  final ValueChanged<ShowFormat> onShowFormatChanged;
  final ValueChanged<bool> onAudioOnlyChanged;
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isShow = kind == SessionKind.interactiveShow;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('Session details', style: theme.textTheme.titleMedium),
        const SizedBox(height: SocioSpace.xs),
        TextField(
          controller: titleController,
          maxLength: 60,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Title',
            hintText: 'Late Night Vinyl Stories',
            border: OutlineInputBorder(),
          ),
        ),
        TextField(
          controller: summaryController,
          maxLength: 240,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'What is it about?',
            hintText: 'One or two sentences so people know what to expect.',
            alignLabelWithHint: true,
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: SocioSpace.sm),
        Text('Category', style: theme.textTheme.titleSmall),
        const SizedBox(height: SocioSpace.xs),
        Wrap(
          spacing: SocioSpace.xs,
          runSpacing: SocioSpace.xs,
          children: <Widget>[
            for (final SessionCategory value in SessionCategory.values)
              ChoiceChip(
                label: Text(value.label),
                selected: category == value,
                showCheckmark: false,
                onSelected: (bool selected) {
                  if (selected) {
                    onCategoryChanged(value);
                  }
                },
              ),
          ],
        ),
        const SizedBox(height: SocioSpace.md),
        Text('Who can find it', style: theme.textTheme.titleSmall),
        const SizedBox(height: SocioSpace.xs),
        Wrap(
          spacing: SocioSpace.xs,
          children: <Widget>[
            for (final SessionVisibility value in <SessionVisibility>[
              SessionVisibility.public,
              SessionVisibility.inviteOnly,
            ])
              ChoiceChip(
                label: Text(value.label),
                selected: visibility == value,
                showCheckmark: false,
                onSelected: (bool selected) {
                  if (selected) {
                    onVisibilityChanged(value);
                  }
                },
              ),
          ],
        ),
        const SizedBox(height: SocioSpace.xxs),
        Text(
          visibility.explanation,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (isShow) ...<Widget>[
          const SizedBox(height: SocioSpace.md),
          Text('Show format', style: theme.textTheme.titleSmall),
          const SizedBox(height: SocioSpace.xs),
          for (final ShowFormat format in ShowFormat.values)
            SocioChoiceRow(
              selected: showFormat == format,
              title: format.label,
              subtitle: format.tagline,
              onTap: () => onShowFormatChanged(format),
            ),
        ],
        const SizedBox(height: SocioSpace.xs),
        SwitchListTile.adaptive(
          value: audioOnly,
          onChanged: onAudioOnlyChanged,
          contentPadding: EdgeInsets.zero,
          title: const Text('Audio only'),
          subtitle: const Text(
            'Cameras stay off. Useful for quiet rooms and low bandwidth.',
          ),
        ),
        if (error != null) ...<Widget>[
          const SizedBox(height: SocioSpace.xs),
          Text(
            error!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
        const SizedBox(height: SocioSpace.sm),
        SocioButton(
          label: isShow ? 'Start the show' : 'Go live',
          icon: isShow ? Icons.play_arrow_rounded : Icons.graphic_eq_rounded,
          size: SocioButtonSize.medium,
          expand: true,
          onPressed: onSubmit,
        ),
      ],
    );
  }
}

class _CallComposer extends StatelessWidget {
  const _CallComposer({
    required this.contacts,
    required this.invitees,
    required this.withVideo,
    required this.onToggleInvitee,
    required this.onVideoChanged,
    required this.onStart,
    required this.busy,
    required this.error,
  });

  final List<CallContact> contacts;
  final Set<String> invitees;
  final bool withVideo;
  final ValueChanged<String> onToggleInvitee;
  final ValueChanged<bool> onVideoChanged;
  final VoidCallback? onStart;
  final bool busy;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('Who are you calling?', style: theme.textTheme.titleMedium),
        const SizedBox(height: SocioSpace.xxs),
        Text(
          'Private calls are not discoverable. Everyone you pick gets an '
          'invitation that ends when the call does.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: SocioSpace.sm),
        if (contacts.isEmpty)
          Text(
            'No contacts yet. Accept an invitation from your inbox first.',
            style: theme.textTheme.bodyMedium,
          )
        else
          Wrap(
            spacing: SocioSpace.xs,
            runSpacing: SocioSpace.xs,
            children: <Widget>[
              for (final CallContact contact in contacts)
                FilterChip(
                  avatar: ProfileAvatar(user: contact.user, size: 22),
                  label: Text(contact.user.firstName),
                  selected: invitees.contains(contact.user.id),
                  onSelected: (bool selected) =>
                      onToggleInvitee(contact.user.id),
                ),
            ],
          ),
        SwitchListTile.adaptive(
          value: withVideo,
          onChanged: onVideoChanged,
          contentPadding: EdgeInsets.zero,
          title: const Text('Start with my camera on'),
          subtitle: const Text('You can turn it off at any time.'),
        ),
        if (error != null)
          Text(
            error!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        const SizedBox(height: SocioSpace.xs),
        SocioButton(
          label: invitees.isEmpty
              ? 'Pick at least one person'
              : 'Start call (${invitees.length + 1})',
          icon: Icons.call_rounded,
          size: SocioButtonSize.medium,
          expand: true,
          onPressed: invitees.isEmpty ? null : onStart,
        ),
      ],
    );
  }
}
