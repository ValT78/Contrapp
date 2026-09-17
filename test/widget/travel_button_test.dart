import 'package:contrapp/common_tiles/bouncy_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('false action result does not navigate or show success',
      (tester) async {
    await tester.pumpWidget(_app(action: () async => false));

    await tester.tap(find.text('Action'));
    await tester.pumpAndSettle();

    expect(find.text('Destination'), findsNothing);
    expect(find.text('Succès'), findsNothing);
  });

  testWidgets('successful action shows feedback then navigates',
      (tester) async {
    await tester.pumpWidget(_app(action: () async => true));

    await tester.tap(find.text('Action'));
    await tester.pumpAndSettle();

    expect(find.text('Destination'), findsOneWidget);
    expect(find.text('Succès'), findsOneWidget);
  });

  testWidgets('failed action shows error calls handler and does not navigate',
      (tester) async {
    Object? reportedError;
    await tester.pumpWidget(
      _app(
        action: () async => throw StateError('failure'),
        onError: (context, error) async {
          reportedError = error;
        },
      ),
    );

    await tester.tap(find.text('Action'));
    await tester.pumpAndSettle();

    expect(reportedError, isA<StateError>());
    expect(find.text('Échec'), findsOneWidget);
    expect(find.text('Destination'), findsNothing);
  });

  testWidgets('busy listenable disables the action and changes its label',
      (tester) async {
    final busy = ValueNotifier<bool>(true);
    var calls = 0;
    await tester.pumpWidget(
      _app(
        action: () async {
          calls++;
          return true;
        },
        busy: busy,
      ),
    );

    expect(find.text('En cours'), findsOneWidget);
    await tester.tap(find.text('En cours'));
    await tester.pump();
    expect(calls, 0);

    busy.value = false;
    await tester.pump();
    await tester.tap(find.text('Action'));
    await tester.pumpAndSettle();
    expect(calls, 1);
    busy.dispose();
  });
}

Widget _app({
  required Future<bool> Function() action,
  TravelButtonErrorHandler? onError,
  ValueNotifier<bool>? busy,
}) {
  return MaterialApp(
    routes: {
      '/destination': (_) => const Scaffold(body: Text('Destination')),
    },
    home: Scaffold(
      body: TravelButton(
        color: Colors.green,
        icon: Icons.play_arrow,
        label: 'Action',
        height: 100,
        width: 300,
        roundedBorder: 12,
        textSize: 20,
        scaleWidthFactor: 1,
        actionFunction: action,
        link: '/destination',
        showSnackBar: true,
        snackBarMessage: 'Succès',
        errorSnackBarMessage: 'Échec',
        onActionError: onError,
        busyListenable: busy,
        busyLabel: 'En cours',
      ),
    ),
  );
}
