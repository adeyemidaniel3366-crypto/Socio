import 'package:material_ui/material_ui.dart';

import 'app_controller.dart';

/// Exposes the [AppController] to the widget tree.
///
/// Widgets that call [SocioScope.of] rebuild when the controller changes;
/// event handlers can use [SocioScope.read] to avoid subscribing.
class SocioScope extends InheritedNotifier<AppController> {
  const SocioScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) {
    final SocioScope? scope =
        context.dependOnInheritedWidgetOfExactType<SocioScope>();
    assert(scope != null, 'No SocioScope found above this widget.');
    return scope!.notifier!;
  }

  static AppController read(BuildContext context) {
    final SocioScope? scope =
        context.getInheritedWidgetOfExactType<SocioScope>();
    assert(scope != null, 'No SocioScope found above this widget.');
    return scope!.notifier!;
  }
}
