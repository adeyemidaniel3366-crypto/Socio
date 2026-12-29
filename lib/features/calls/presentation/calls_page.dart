import 'package:material_ui/material_ui.dart';

import '../../../app/app_controller.dart';
import '../../../app/routing/socio_routes.dart';
import '../../../app/socio_scope.dart';
import '../../../app/theme/socio_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/avatar_bubble.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/socio_button.dart';
import '../../../core/widgets/socio_surfaces.dart';
import '../../../domain/domain.dart';

/// Calls: private conversations with people you know.
class CallsPage extends StatefulWidget {
  const CallsPage({super.key});

  @override
  State<CallsPage> createState() => _CallsPageState();
}

class _CallsPageState extends State<CallsPage> {
  AsyncValue<List<CallContact>> _contacts =
      const AsyncValue<List<CallContact>>.loading();
  bool _initialised = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialised) {
      _initialised = true;
      _load();
    }
  }

  Future<void> _load() async {
    final AppController app = SocioScope.read(context);
    setState(() {
      _contacts = const AsyncValue<List<CallContact>>.loading();
    });
    try {
      final List<CallContact> contacts = await app.loadContacts();
      if (!mounted) {
        return;
      }
      setState(() {
        _contacts = AsyncValue<List<CallContact>>.data(contacts);
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _contacts = AsyncValue<List<CallContact>>.error(error);
      });
    }
  }

  Future<void> _startCall(List<CallContact> contacts) async {
    final _CallRequest? request = await showModalBottomSheet<_CallRequest>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) =>
          _StartCallSheet(contacts: contacts),
    );
    if (request == null || !mounted) {
      return;
    }
    await _launch(request.invitees, withVideo: request.withVideo);
  }

  Future<void> _callContact(CallContact contact) async {
    await _launch(<UserProfile>[contact.user], withVideo: true);
  }

  Future<void> _launch(
    List<UserProfile> invitees, {
    required bool withVideo,
  }) async {
    final AppController app = SocioScope.read(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      final SocioSession call = await app.startPrivateCall(
        invitees: invitees,
        withVideo: withVideo,
      );
      if (!mounted) {
        return;
      }
      await SocioRoutes.openCall(context, call.id);
    } catch (error) {
      messenger.showSnackBar(
        const SnackBar(content: Text('We could not start that call.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: <Widget>[
          const SocioPageHeader(
            title: 'Calls',
            subtitle: 'Private rooms for people you already know.',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: SocioSpace.md),
            child: _contacts.when(
              onLoading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: SocioSpace.xl),
                child: SocioLoading(message: 'Loading your contacts…'),
              ),
              onError: (Object error) => SocioErrorView(
                message: 'Your contacts did not load.',
                onRetry: _load,
              ),
              onData: (List<CallContact> contacts) =>
                  _buildContent(context, theme, contacts),
            ),
          ),
          const SizedBox(height: SocioSpace.xxl),
        ],
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    ThemeData theme,
    List<CallContact> contacts,
  ) {
    final List<CallContact> favourites =
        contacts.where((CallContact c) => c.isFavourite).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SocioCard(
          color: theme.colorScheme.primaryContainer,
          showBorder: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 18,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: SocioSpace.xs),
                  Text(
                    'Private by default',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: SocioSpace.xxs),
              Text(
                'Calls are never listed in Discover. Only invited people get '
                'the link, and you can block or report anyone from inside.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: SocioSpace.sm),
              SocioButton(
                label: 'Start a private call',
                icon: Icons.videocam_rounded,
                size: SocioButtonSize.medium,
                onPressed: () => _startCall(contacts),
              ),
            ],
          ),
        ),
        if (favourites.isNotEmpty) ...<Widget>[
          const SocioSectionHeader(
            title: 'Favourites',
            subtitle: 'One tap to call',
          ),
          SizedBox(
            height: 116,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: favourites.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const SizedBox(width: SocioSpace.sm),
              itemBuilder: (BuildContext context, int index) {
                final CallContact contact = favourites[index];
                return SizedBox(
                  width: 92,
                  child: Column(
                    children: <Widget>[
                      InkWell(
                        borderRadius: BorderRadius.circular(32),
                        onTap: contact.canCallBack
                            ? () => _callContact(contact)
                            : null,
                        child: ProfileAvatar(
                          user: contact.user,
                          size: 60,
                        ),
                      ),
                      const SizedBox(height: SocioSpace.xxs),
                      Text(
                        contact.user.firstName,
                        style: theme.textTheme.labelMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        contact.lastInteraction,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
        const SocioSectionHeader(
          title: 'Recent',
          subtitle: 'People you have talked to lately',
        ),
        if (contacts.isEmpty)
          SocioCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('No contacts yet', style: theme.textTheme.titleSmall),
                const SizedBox(height: SocioSpace.xxs),
                Text(
                  'Invite someone to Socio, or accept an invitation from your '
                  'inbox, and they will appear here.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          )
        else
          Column(
            children: <Widget>[
              for (final CallContact contact in contacts)
                Padding(
                  padding: const EdgeInsets.only(bottom: SocioSpace.sm),
                  child: SocioCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SocioSpace.sm,
                      vertical: SocioSpace.xs,
                    ),
                    child: Row(
                      children: <Widget>[
                        ProfileAvatar(user: contact.user, size: 44),
                        const SizedBox(width: SocioSpace.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                contact.user.displayName,
                                style: theme.textTheme.titleSmall,
                              ),
                              Text(
                                contact.lastInteraction.isEmpty
                                    ? '@${contact.user.handle}'
                                    : contact.lastInteraction,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton.filledTonal(
                          tooltip: 'Call ${contact.user.firstName}',
                          onPressed: contact.canCallBack
                              ? () => _callContact(contact)
                              : null,
                          icon: const Icon(Icons.videocam_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _CallRequest {
  const _CallRequest({required this.invitees, required this.withVideo});

  final List<UserProfile> invitees;
  final bool withVideo;
}

class _StartCallSheet extends StatefulWidget {
  const _StartCallSheet({required this.contacts});

  final List<CallContact> contacts;

  @override
  State<_StartCallSheet> createState() => _StartCallSheetState();
}

class _StartCallSheetState extends State<_StartCallSheet> {
  final Set<String> _selected = <String>{};
  bool _withVideo = true;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        SocioSpace.md,
        0,
        SocioSpace.md,
        MediaQuery.viewInsetsOf(context).bottom + SocioSpace.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('Start a private call', style: theme.textTheme.titleLarge),
          const SizedBox(height: SocioSpace.xxs),
          Text(
            'Pick one or two people. Invitations expire when the call ends.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: SocioSpace.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 320),
            child: widget.contacts.isEmpty
                ? const SocioEmptyView(
                    icon: Icons.person_add_alt_rounded,
                    title: 'No contacts to call',
                    message: 'Accept an invitation first, then try again.',
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: widget.contacts.length,
                    itemBuilder: (BuildContext context, int index) {
                      final CallContact contact = widget.contacts[index];
                      final bool selected =
                          _selected.contains(contact.user.id);
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: ProfileAvatar(user: contact.user, size: 40),
                        title: Text(contact.user.displayName),
                        subtitle: Text('@${contact.user.handle}'),
                        trailing: Icon(
                          selected
                              ? Icons.check_circle_rounded
                              : Icons.circle_outlined,
                          color: selected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.outline,
                        ),
                        onTap: () {
                          setState(() {
                            if (selected) {
                              _selected.remove(contact.user.id);
                            } else {
                              _selected.add(contact.user.id);
                            }
                          });
                        },
                      );
                    },
                  ),
          ),
          SwitchListTile.adaptive(
            value: _withVideo,
            onChanged: (bool value) => setState(() {
              _withVideo = value;
            }),
            contentPadding: EdgeInsets.zero,
            title: const Text('Start with my camera on'),
            subtitle: const Text('You can turn it off at any time.'),
          ),
          const SizedBox(height: SocioSpace.xs),
          SocioButton(
            label: _selected.isEmpty
                ? 'Choose someone to call'
                : 'Start call (${_selected.length + 1})',
            icon: Icons.call_rounded,
            size: SocioButtonSize.medium,
            expand: true,
            onPressed: _selected.isEmpty
                ? null
                : () {
                    final List<UserProfile> invitees = widget.contacts
                        .where((CallContact c) => _selected.contains(c.user.id))
                        .map((CallContact c) => c.user)
                        .toList();
                    Navigator.of(context).pop(
                      _CallRequest(invitees: invitees, withVideo: _withVideo),
                    );
                  },
          ),
        ],
      ),
    );
  }
}
