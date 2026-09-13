import 'dart:io';

import 'package:contrapp/create_pdf.dart';
import 'package:contrapp/main.dart' as app;
import 'package:contrapp/object/contract_calendar.dart';
import 'package:contrapp/object/equipment.dart';
import 'package:contrapp/object/machine.dart';
import 'package:contrapp/object/operation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    app.resetAppData();
    app.oldContractPaths = {};
    app.equipPicked.equipList = [];
    app.selectedCalendar = <String, Map<String, dynamic>>{};
  });

  test(
    'createPdfFromMarkdown writes a non empty pdf with the expected file name in Contrat',
    () async {
      final tempDir = await _createTempWorkspace('pdf_generation');
      final originalCurrentDirectory = Directory.current;

      try {
        Directory.current = tempDir;
        await File(
          '${originalCurrentDirectory.path}${Platform.pathSeparator}assets'
          '${Platform.pathSeparator}template.md',
        ).copy('${tempDir.path}${Platform.pathSeparator}template.md');
        final rootCgv = File(
          '${tempDir.path}${Platform.pathSeparator}Mes CGV.txt',
        );
        await rootCgv.writeAsString('Conditions generales de vente');

        app.variablesContrat['entreprise'] = 'Client PDF';
        app.variablesContrat['adresse1'] = '5 avenue du Test';
        app.variablesContrat['adresse2'] = '69000 Lyon';
        app.variablesContrat['capital'] = '10000';
        app.variablesContrat['matricule'] = 'PDF123';
        app.variablesContrat['date'] = '20/03/2026';
        app.variablesContrat['versionContrat'] = 4;
        app.customTva = 20;
        app.montantAstreinte = 0;
        app.tauxHoraire = 100;
        app.attachList = [];

        app.equipPicked.equipList = [
          Equipment(
            equipName: 'Vitrine murale',
            operations: [
              Operation(
                operationName: 'Entretien trimestriel',
                visits: 4,
                defaultSelected: true,
              ),
            ],
            machines: [
              Machine(
                information: 'Carrier - Magasin',
                number: 1,
                visitsPerYear: 4,
                minutesExpected: 60,
              ),
            ],
          ),
        ];

        app.selectedCalendar = {
          'Vitrine murale': {
            'months': {
              for (final month in calendarMonths)
                month: month == 'Jan' || month == 'Jul',
            },
            'operations': {
              'Entretien trimestriel': {
                for (final month in calendarMonths)
                  month: month == 'Jan' || month == 'Jul',
              },
            },
          },
        };

        app.recomputeContractTotalsFromMachines();

        final expectedPdf = File(
          '${tempDir.path}${Platform.pathSeparator}Contrat'
          '${Platform.pathSeparator}Client PDF'
          '${Platform.pathSeparator}${app.generateNomFichier()}'
          '${Platform.pathSeparator}${app.generateNomFichier()}.pdf',
        );
        final expectedCgv = File(
          '${expectedPdf.parent.path}${Platform.pathSeparator}${rootCgv.uri.pathSegments.last}',
        );

        await createPdfFromMarkdown();

        expect(await expectedPdf.exists(), isTrue);
        expect(await expectedCgv.exists(), isTrue);

        final pdfBytes = await expectedPdf.readAsBytes();
        expect(pdfBytes, isNotEmpty);
        expect(String.fromCharCodes(pdfBytes.take(4)), '%PDF');
        expect(await expectedPdf.length(), greaterThan(1000));

        const previewPath = String.fromEnvironment('CONTRAPP_PDF_PREVIEW');
        if (previewPath.isNotEmpty) {
          final previewFile = File(previewPath);
          await previewFile.parent.create(recursive: true);
          await expectedPdf.copy(previewFile.path);
        }
      } finally {
        Directory.current = originalCurrentDirectory;
        await _deleteIfExists(tempDir);
      }
    },
  );
}

Future<Directory> _createTempWorkspace(String name) async {
  final baseDir = Directory(
    'build${Platform.pathSeparator}test_integration',
  ).absolute;
  await baseDir.create(recursive: true);
  final tempDir = Directory(
    '${baseDir.path}${Platform.pathSeparator}${name}_${DateTime.now().microsecondsSinceEpoch}',
  );
  await tempDir.create(recursive: true);
  return tempDir;
}

Future<void> _deleteIfExists(Directory directory) async {
  if (await directory.exists()) {
    await directory.delete(recursive: true);
  }
}
