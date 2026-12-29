import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/calls/presentation/calls_page.dart';
import '../../features/create/presentation/create_page.dart';
import '../../features/discover/presentation/discover_page.dart';
import '../../features/inbox/presentation/inbox_page.dart';
import '../../core/widgets/async_view.dart';
import '../app_controller.dart';
import '../socio_scope.dart';

/// The four primary destinations from the product brief:
/// Discover, Calls, Create and Inbox.
class SocioShell extends StatefulWidget {
  const SocioShell({super.key});

  @override
  State<SocioShell> createState() => _SocioShellState();
}

class _SocioShellState extends State<SocioShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final AppController app = SocioScope.of(context);

    if (app.isLoading && app.sessions.isEmpty) {
      return const Scaffold(
        body: Center(child: SocioLoading(message: 'Opening Socio…')),
      );
    }
    if (app.error != null && app.sessions.isEmpty) {
      return Scaffold(
        body: SocioErrorView(
          title: 'Socio could not start',
          message: 'Check your connection and try again.',
          onRetry: app.initialize,
        ),
      );
    }

    final int unread = app.unreadInboxCount;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _index,
          children: const <Widget>[
            DiscoverPage(),
            CallsPage(),
            CreatePage(),
            InboxPage(),
          ],
        ),
      ),
      bottomNavigationBar: M3ENavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (int index) {
          setState(() {
            _index = index;
          });
        },
        destinations: <M3ENavigationBarDestination>[
          M3ENavigationBarDestination(
            icon: const Icon(Icons.explore_outlined),
            selectedIcon: const Icon(Icons.explore),
            label: 'Discover',
          ),
          M3ENavigationBarDestination(
            icon: const Icon(Icons.videocam_outlined),
            selectedIcon: const Icon(Icons.videocam),
            label: 'Calls',
          ),
          M3ENavigationBarDestination(
            icon: const Icon(Icons.add_circle_outline_rounded),
            selectedIcon: const Icon(Icons.add_circle_rounded),
            label: 'Create',
          ),
          M3ENavigationBarDestination(
            icon: const Icon(Icons.inbox_outlined),
            selectedIcon: const Icon(Icons.inbox_rounded),
            label: 'Inbox',
            badgeCount: unread == 0 ? null : unread,
          ),
        ],
      ),
    );
  }
}
