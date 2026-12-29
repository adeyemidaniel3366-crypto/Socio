import 'package:flutter_test/flutter_test.dart';
import 'package:socio/app/socio_app.dart';
import 'package:socio/data/in_memory_socio_repository.dart';

/// Boots the real app against the in-memory repository and checks the shell.
///
/// Deliberately uses `pump` rather than `pumpAndSettle`: the live badge pulses
/// forever, so the tree never settles while a live session is on screen.
void main() {
  testWidgets('shows the four primary destinations', (WidgetTester tester) async {
    await tester.pumpWidget(
      SocioApp(repository: InMemorySocioRepository(latency: Duration.zero)),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Discover'), findsWidgets);
    expect(find.text('Calls'), findsWidgets);
    expect(find.text('Create'), findsWidgets);
    expect(find.text('Inbox'), findsWidgets);
  });

  testWidgets('switches to the Calls destination when tapped',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      SocioApp(repository: InMemorySocioRepository(latency: Duration.zero)),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Calls').last);
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Private by default'), findsOneWidget);
  });
}
