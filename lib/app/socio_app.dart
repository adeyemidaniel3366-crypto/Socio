import 'package:material_ui/material_ui.dart';

import '../data/socio_repository.dart';
import '../domain/domain.dart';
import 'accessibility_frame.dart';
import 'app_controller.dart';
import 'shell/socio_shell.dart';
import 'socio_scope.dart';
import 'theme/expressive_scope.dart';
import 'theme/socio_theme.dart';

/// Root widget: owns the controller, the theme and the navigation shell.
class SocioApp extends StatefulWidget {
  const SocioApp({super.key, required this.repository});

  final SocioRepository repository;

  @override
  State<SocioApp> createState() => _SocioAppState();
}

class _SocioAppState extends State<SocioApp> {
  late final AppController _controller =
      AppController(repository: widget.repository);
  late final ThemeData _lightTheme = SocioTheme.light();
  late final ThemeData _darkTheme = SocioTheme.dark();

  @override
  void initState() {
    super.initState();
    _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  ThemeMode _themeModeFor(ThemePreference preference) {
    switch (preference) {
      case ThemePreference.system:
        return ThemeMode.system;
      case ThemePreference.light:
        return ThemeMode.light;
      case ThemePreference.dark:
        return ThemeMode.dark;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SocioScope(
      controller: _controller,
      child: ValueListenableBuilder<AppSettings>(
        valueListenable: _controller.settingsNotifier,
        builder: (BuildContext context, AppSettings settings, Widget? _) {
          return MaterialApp(
            title: 'Socio',
            debugShowCheckedModeBanner: false,
            theme: _lightTheme,
            darkTheme: _darkTheme,
            themeMode: _themeModeFor(settings.themePreference),
            home: const SocioShell(),
            builder: (BuildContext context, Widget? child) {
              return AccessibilityFrame(
                settings: settings,
                child: ExpressiveScope(
                  child: child ?? const SizedBox.shrink(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
