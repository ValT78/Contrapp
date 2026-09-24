import 'package:contrapp/main.dart' as app;
import 'package:contrapp/skeleton/complement_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    app.resetAppData();
    app.montantHT = 1000;
    app.customTva = 20;
  });

  testWidgets('ComplementEditor presents option prices in HT and both totals',
      (tester) async {
    tester.view.physicalSize = const Size(2400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(2400, 1800),
            textScaler: TextScaler.linear(0.5),
          ),
          child:
              Scaffold(body: SingleChildScrollView(child: ComplementEditor())),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Options tarifaires HT'), findsOneWidget);
    expect(find.text('Théorique x1 HT'), findsNWidgets(3));
    expect(find.text('Prix réel x1 HT'), findsNWidgets(3));
    expect(find.text('Théorique x12 HT / mois'), findsNWidgets(3));
    expect(find.text('Prix réel x12 HT / mois'), findsNWidgets(3));
    expect(find.text('Total HT'), findsOneWidget);
    expect(find.text('Total TTC'), findsOneWidget);
  });
}
