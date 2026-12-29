import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:socio/app/theme/socio_theme.dart';
import 'package:socio/core/widgets/async_view.dart';

Widget wrap(Widget child) {
  return MaterialApp(
    theme: SocioTheme.light(),
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('loading view announces its message', (WidgetTester tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    addTearDown(handle.dispose);

    await tester.pumpWidget(wrap(const SocioLoading(message: 'Finding rooms…')));
    await tester.pump();

    expect(find.text('Finding rooms…'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.bySemanticsLabel('Finding rooms…'), findsOneWidget);
  });

  testWidgets('error view shows a message and hides retry when unavailable',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      wrap(const SocioErrorView(message: 'Network unavailable.')),
    );
    await tester.pump();

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Network unavailable.'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('empty view shows its title, message and action',
      (WidgetTester tester) async {
    bool tapped = false;
    await tester.pumpWidget(
      wrap(
        SocioEmptyView(
          title: 'Nothing here yet',
          message: 'Invitations arrive here.',
          action: TextButton(
            onPressed: () => tapped = true,
            child: const Text('Refresh'),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Nothing here yet'), findsOneWidget);
    expect(find.text('Invitations arrive here.'), findsOneWidget);

    await tester.tap(find.text('Refresh'));
    await tester.pump();

    expect(tapped, isTrue);
  });
}
