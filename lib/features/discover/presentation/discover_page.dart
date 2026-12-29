import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../app/app_controller.dart';
import '../../../core/errors/app_failure.dart';
import '../../../app/routing/socio_routes.dart';
import '../../../app/socio_scope.dart';
import '../../../app/theme/socio_theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/socio_surfaces.dart';
import '../../../domain/domain.dart';
import 'widgets/session_card.dart';

/// Discover: live rooms, interactive shows and upcoming community sessions.
class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  bool _initialised = false;
  String _query = '';
  SessionCategory? _category;
  int _knownSessionCount = 0;

  /// Monotonically increasing token used to ignore stale discovery responses.
  ///
  /// Repositories may complete requests out of order (especially once backed
  /// by a network API). Only the most recently requested query/filter may
  /// update the visible results.
  int _requestVersion = 0;

  AsyncValue<List<SocioSession>> _results =
      const AsyncValue<List<SocioSession>>.loading();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialised) {
      _initialised = true;
      final AppController app = SocioScope.of(context);
      _knownSessionCount = app.sessions.length;
      _load();
      return;
    }
    // New sessions or joins elsewhere in the app should show up here without
    // asking the user to pull to refresh.
    final AppController app = SocioScope.of(context);
    if (app.sessions.length != _knownSessionCount) {
      _knownSessionCount = app.sessions.length;
      _load();
    }
  }

  @override
  void dispose() {
    // Invalidate any request that is still awaiting the repository.
    _requestVersion++;
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final int requestVersion = ++_requestVersion;
    final String query = _query.trim();
    final SessionCategory? category = _category;
    final AppController app = SocioScope.read(context);

    setState(() {
      _results = const AsyncValue<List<SocioSession>>.loading();
    });

    try {
      final List<SocioSession> sessions = await app.repository.discoverSessions(
        query: query,
        category: category,
      );

      // A newer search/filter may have started while this request was in
      // flight. Never let an older response replace the current results.
      if (!mounted || requestVersion != _requestVersion) {
        return;
      }

      setState(() {
        _results = AsyncValue<List<SocioSession>>.data(sessions);
      });
    } catch (error) {
      if (!mounted || requestVersion != _requestVersion) {
        return;
      }

      setState(() {
        _results = AsyncValue<List<SocioSession>>.error(error);
      });
    }
  }

  void _onQueryChanged(String value) {
    _query = value;

    // Invalidate an in-flight request immediately, not only after the
    // debounce interval. This prevents stale results flashing while typing.
    _requestVersion++;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 260), _load);
  }

  void _selectCategory(SessionCategory? category) {
    setState(() {
      _category = category;
    });
    _load();
  }

  String _greeting(DateTime now) {
    if (now.hour < 12) {
      return 'Good morning';
    }
    if (now.hour < 18) {
      return 'Good afternoon';
    }
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final AppController app = SocioScope.of(context);
    final DateTime now = app.clock();
    final ThemeData theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: _load,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SocioPageHeader(
                  title: '${_greeting(now)}, ${app.currentUser.firstName}',
                  subtitle: 'Find a conversation worth joining.',
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SocioSpace.md,
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onQueryChanged,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search rooms, shows, people',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _searchController.clear();
                                _onQueryChanged('');
                              },
                            ),
                      filled: true,
                      fillColor: theme.colorScheme.surfaceContainerLow,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: SocioSpace.md,
                        vertical: SocioSpace.sm,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(SocioRadii.pill),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(SocioRadii.pill),
                        borderSide: BorderSide(
                          color: theme.colorScheme.outlineVariant
                              .withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: SocioSpace.sm),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: SocioSpace.md,
                    ),
                    itemCount: SessionCategory.values.length + 1,
                    separatorBuilder: (BuildContext context, int index) =>
                        const SizedBox(width: SocioSpace.xs),
                    itemBuilder: (BuildContext context, int index) {
                      final SessionCategory? category = index == 0
                          ? null
                          : SessionCategory.values[index - 1];
                      final bool selected = _category == category;
                      return ChoiceChip(
                        label: Text(category?.label ?? 'All'),
                        selected: selected,
                        showCheckmark: false,
                        onSelected: (bool value) =>
                            _selectCategory(value ? category : null),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          ..._buildResults(now),
          const SliverToBoxAdapter(child: _DiscoverFooter()),
        ],
      ),
    );
  }

  List<Widget> _buildResults(DateTime now) {
    return <Widget>[
      SliverToBoxAdapter(
        child: _results.when(
          onLoading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: SocioSpace.xxl),
            child: SocioLoading(message: 'Finding rooms…'),
          ),
          onError: (Object error) => Padding(
            padding: const EdgeInsets.symmetric(vertical: SocioSpace.lg),
            child: SocioErrorView(
              message: error is AppFailure
                  ? error.message
                  : 'We could not load sessions right now.',
              onRetry: _load,
            ),
          ),
          onData: (List<SocioSession> sessions) {
            final List<SocioSession> live = sessions
                .where((SocioSession s) =>
                    s.isLive && s.kind != SessionKind.interactiveShow)
                .toList();
            final List<SocioSession> shows = sessions
                .where((SocioSession s) =>
                    s.kind == SessionKind.interactiveShow)
                .toList();
            final List<SocioSession> upcoming = sessions
                .where((SocioSession s) =>
                    s.isUpcoming && s.kind != SessionKind.interactiveShow)
                .toList();

            if (sessions.isEmpty) {
              return SocioEmptyView(
                icon: _query.isEmpty
                    ? Icons.explore_off_rounded
                    : Icons.search_off_rounded,
                title: _query.isEmpty
                    ? 'No public sessions right now'
                    : 'Nothing matches “‘$_query’”',
                message: _query.isEmpty
                    ? 'Live rooms and shows appear here as hosts open them. '
                        'You can start your own from the Create tab.'
                    : 'Try another word, or clear the filters to see every '
                        'public room.',
                action: _query.isEmpty
                    ? null
                    : TextButton(
                        onPressed: () {
                          _searchController.clear();
                          _onQueryChanged('');
                        },
                        child: const Text('Clear search'),
                      ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (live.isNotEmpty) ...<Widget>[
                  SocioSectionHeader(
                    title: 'Live now',
                    subtitle: '${live.length} '
                        '${live.length == 1 ? 'room' : 'rooms'} in progress',
                  ),
                  SizedBox(
                    height: 300,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: SocioSpace.md,
                      ),
                      itemCount: live.length,
                      separatorBuilder:
                          (BuildContext context, int index) =>
                              const SizedBox(width: SocioSpace.sm),
                      itemBuilder: (BuildContext context, int index) {
                        final SocioSession session = live[index];
                        return SessionCard(
                          session: session,
                          now: now,
                          onTap: () => SocioRoutes.openSessionDetail(
                            context,
                            session.id,
                          ),
                        );
                      },
                    ),
                  ),
                ],
                if (shows.isNotEmpty) ...<Widget>[
                  SocioSectionHeader(
                    title: 'Interactive shows',
                    subtitle: 'Polls, quizzes and prompts — join in, not just '
                        'watch',
                  ),
                  SizedBox(
                    height: 300,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: SocioSpace.md,
                      ),
                      itemCount: shows.length,
                      separatorBuilder:
                          (BuildContext context, int index) =>
                              const SizedBox(width: SocioSpace.sm),
                      itemBuilder: (BuildContext context, int index) {
                        final SocioSession session = shows[index];
                        return SessionCard(
                          session: session,
                          now: now,
                          onTap: () => SocioRoutes.openSessionDetail(
                            context,
                            session.id,
                          ),
                        );
                      },
                    ),
                  ),
                ],
                if (upcoming.isNotEmpty) ...<Widget>[
                  SocioSectionHeader(
                    title: 'Coming up',
                    subtitle: 'Save a spot and we will remind you',
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SocioSpace.md,
                    ),
                    child: Column(
                      children: <Widget>[
                        for (final SocioSession session in upcoming)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: SocioSpace.sm,
                            ),
                            child: SessionListTile(
                              session: session,
                              now: now,
                              onTap: () => SocioRoutes.openSessionDetail(
                                context,
                                session.id,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    ];
  }
}

class _DiscoverFooter extends StatelessWidget {
  const _DiscoverFooter();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SocioSpace.md,
        SocioSpace.lg,
        SocioSpace.md,
        SocioSpace.xxl,
      ),
      child: SocioCard(
        color: theme.colorScheme.surfaceContainer,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.shield_outlined,
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: SocioSpace.xs),
                Text('A note on safety', style: theme.textTheme.titleSmall),
              ],
            ),
            const SizedBox(height: SocioSpace.xs),
            Text(
              'Only public sessions appear here. Private calls never do. '
              'Hosts approve every audience member who asks to speak, and you '
              'can report or block anyone from inside a room.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: SocioSpace.xs),
            TextButton(
              onPressed: () => SocioRoutes.openCommunityStandards(context),
              child: const Text('Read the community standards'),
            ),
          ],
        ),
      ),
    );
  }
}
