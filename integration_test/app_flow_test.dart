import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:socio/app/socio_app.dart';
import 'package:socio/data/in_memory_socio_repository.dart';

/// Device-level smoke test for the primary navigation.
///
/// Run with a connected device or emulator:
/// `flutter test integration_test`
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('moves between the four primary destinations',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      SocioApp(
        repository: InMemorySocioRepository(latency: Duration.zero),
      ),
    );
    // Give the in-memory bootstrap and the first layout a few frames.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Discover'), findsWidgets);

    await tester.tap(find.text('Calls').last);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Private by default'), findsOneWidget);

    await tester.tap(find.text('Create').last);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Session details'), findsOneWidget);

    await tester.tap(find.text('Inbox').last);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Mark all read'), findsWidgets);
  });
}
