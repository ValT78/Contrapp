import 'package:contrapp/pdf/pdf_template_help_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('PDF template help lists variables commands and pricing headers',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showPdfTemplateHelpDialog(context),
              child: const Text('Ouvrir'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();

    expect(find.text('Variables disponibles'), findsOneWidget);
    expect(find.textContaining('{{ nomSignataire }}'), findsOneWidget);
    expect(find.textContaining('{{ detail_prix }}'), findsWidgets);
    expect(find.textContaining('en-tête 1'), findsWidgets);
    expect(find.textContaining('{{ signatures }}'), findsWidgets);
  });
}
