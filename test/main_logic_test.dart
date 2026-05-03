import 'dart:convert';
import 'dart:io';

import 'package:contrapp/main.dart' as app;
import 'package:contrapp/object/equipment.dart';
import 'package:contrapp/object/machine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    app.contractDurations = [];
    app.contractSigners = [];
    app.resetAppData();
    app.oldContractPaths = {};
    app.equipPicked.equipList = [];
    app.equipToPick.equipList = [];
    app.selectedCalendar = <String, Map<String, dynamic>>{};
  });

  group('Contract totals and identifiers', () {
    test(
      'refreshMachineDerivedValues computes rounded hours and ceiled price from machine settings',
      () {
        final machine = Machine(
          minutesExpected: 95,
          number: 1,
          visitsPerYear: 1,
        );

        app.tauxHoraire = 100;
        app.refreshMachineDerivedValues(machine);

        expect(machine.hoursExpectedNotifier.value, 1.58);
        expect(machine.priceNotifier.value, 158);
      },
    );

    test(
      'recomputeContractTotalsFromMachines aggregates all machines and applies astreinte and TVA',
      () {
        app.tauxHoraire = 100;
        app.customTva = 10;
        app.montantAstreinte = 50;
        app.equipPicked.equipList = [
          Equipment(
            equipName: 'Chambre froide',
            machines: [
              Machine(minutesExpected: 60, number: 2, visitsPerYear: 2),
            ],
          ),
          Equipment(
            equipName: 'Vitrine',
            machines: [
              Machine(minutesExpected: 30, number: 1, visitsPerYear: 4),
            ],
          ),
        ];

        app.recomputeContractTotalsFromMachines();

        expect(app.hoursOfWorkNotifier.value, 6.0);
        expect(app.montantHTNotifier.value, 600);
        expect(app.totalHTNotifier.value, 650);
        expect(app.montantTTCNotifier.value, 715);
        expect(
            app.equipPicked.equipList.first.machines.first.priceNotifier.value,
            400);
        expect(
            app.equipPicked.equipList.last.machines.first.priceNotifier.value,
            200);
      },
    );

    test(
      'updateMachineAndContractTotals updates only the delta of the edited machine',
      () {
        app.tauxHoraire = 100;
        final editedMachine = Machine(
          minutesExpected: 60,
          number: 1,
          visitsPerYear: 1,
        );
        final untouchedMachine = Machine(
          minutesExpected: 60,
          number: 1,
          visitsPerYear: 2,
        );

        app.equipPicked.equipList = [
          Equipment(
            equipName: 'Centrale',
            machines: [editedMachine, untouchedMachine],
          ),
        ];

        app.recomputeContractTotalsFromMachines();
        app.updateMachineAndContractTotals(
          editedMachine,
          number: 3,
          minutesExpected: 30,
        );

        expect(editedMachine.hoursExpectedNotifier.value, 1.5);
        expect(editedMachine.priceNotifier.value, 150);
        expect(untouchedMachine.hoursExpectedNotifier.value, 2.0);
        expect(untouchedMachine.priceNotifier.value, 200);
        expect(app.hoursOfWorkNotifier.value, 3.5);
        expect(app.montantHTNotifier.value, 350);
      },
    );

    test(
      'generateNumeroContrat and generateNomFichier use the contract date version and company name',
      () {
        app.variablesContrat['date'] = '05/09/2026';
        app.variablesContrat['versionContrat'] = 7;
        app.variablesContrat['entreprise'] = 'Client Test';

        expect(app.generateNumeroContrat(), '260905007');
        expect(app.generateNomFichier(), 'Client Test-260905007');
      },
    );

    test(
      'addContractToHistoric keeps only the 100 newest entries when a new contract is added',
      () {
        app.oldContractPaths = {
          for (int i = 0; i < app.maxRecentContractRecords; i++)
            'contrat_$i': {
              'path': 'C:/tmp/contrat_$i.cntrt',
              'date':
                  DateTime(2026, 1, 1).add(Duration(days: i)).toIso8601String(),
            },
        };

        app.addContractToHistoric('contrat_recent', 'C:/tmp/recent.cntrt');

        expect(app.oldContractPaths, hasLength(app.maxRecentContractRecords));
        expect(app.oldContractPaths.containsKey('contrat_0'), isFalse);
        expect(app.oldContractPaths['contrat_recent']?['path'],
            'C:/tmp/recent.cntrt');
      },
    );

    test(
      'modifyApp writes a trimmed recent contract history to contrapp',
      () async {
        final tempDir = await _createTempWorkspace('trim_recent_contracts');
        final originalCurrentDirectory = Directory.current;

        try {
          Directory.current = tempDir;
          app.oldContractPaths = {
            for (int i = 0; i < app.maxRecentContractRecords + 1; i++)
              'contrat_$i': {
                'path': 'C:/tmp/contrat_$i.cntrt',
                'date': DateTime(2026, 1, 1)
                    .add(Duration(days: i))
                    .toIso8601String(),
              },
          };

          await app.modifyApp();

          final persistedAppFile = File(
            '${tempDir.path}${Platform.pathSeparator}default.contrapp',
          );
          final persistedData =
              jsonDecode(await persistedAppFile.readAsString())
                  as Map<String, dynamic>;
          final persistedRecentContracts =
              persistedData['oldContractPaths'] as Map<String, dynamic>;

          expect(
            persistedRecentContracts,
            hasLength(app.maxRecentContractRecords),
          );
          expect(persistedRecentContracts.containsKey('contrat_0'), isFalse);
          expect(app.oldContractPaths.containsKey('contrat_0'), isFalse);
        } finally {
          Directory.current = originalCurrentDirectory;
          await _deleteIfExists(tempDir);
        }
      },
    );

    test(
      'saveContract writes the cntrt file in the client contract directory',
      () async {
        final tempDir = await _createTempWorkspace('contract_save');
        final originalCurrentDirectory = Directory.current;

        try {
          Directory.current = tempDir;
          app.variablesContrat['date'] = '05/09/2026';
          app.variablesContrat['versionContrat'] = 7;
          app.variablesContrat['entreprise'] = 'Client Test / Lyon';

          final saved = await app.saveContract();

          final expectedFile = File(
            '${tempDir.path}${Platform.pathSeparator}Contrat'
            '${Platform.pathSeparator}Client Test Lyon'
            '${Platform.pathSeparator}Client Test Lyon-260905007.cntrt',
          );

          expect(saved, isTrue);
          expect(await expectedFile.exists(), isTrue);
          expect(app.oldContractPaths.values.single['path'], expectedFile.path);
        } finally {
          Directory.current = originalCurrentDirectory;
          await _deleteIfExists(tempDir);
        }
      },
    );

    test(
      'resetAppData clears mutable contract state and resets totals',
      () {
        app.variablesContrat['entreprise'] = 'A effacer';
        app.attachList = ['piece-jointe'];
        app.equipPicked.equipList = [
          Equipment(equipName: 'A supprimer', machines: [Machine()]),
        ];
        app.tauxHoraire = 120;
        app.montantAstreinte = 45;
        app.montantHT = 300;
        app.selectedCalendar = {
          'A supprimer': {
            'months': {'Jan': true},
            'operations': <String, Map<String, bool>>{},
          },
        };

        app.resetAppData();

        expect(app.variablesContrat['entreprise'], '');
        expect(app.attachList, isEmpty);
        expect(app.equipPicked.equipList, isEmpty);
        expect(app.selectedCalendar, isEmpty);
        expect(app.tauxHoraire, 0);
        expect(app.montantHTNotifier.value, 0);
        expect(app.totalHTNotifier.value, 0);
        expect(app.montantTTCNotifier.value, 0);
        expect(app.hoursOfWorkNotifier.value, 0.0);
      },
    );

    test(
      'contract duration helpers keep an empty initial value and normalize the selected value',
      () {
        expect(app.loadContractDurations({}), isEmpty);
        expect(
          app.loadContractDurations({
            'contractDurations': [
              '  3 ans   renouvelable  ',
              '3 ans renouvelable',
              '',
            ],
          }),
          ['3 ans renouvelable'],
        );

        app.ensureContractDurationSelection();
        expect(app.variablesContrat['dureeContrat'], '');

        app.contractDurations = ['3 ans ferme'];
        app.variablesContrat['dureeContrat'] = '';
        app.ensureContractDurationSelection();
        expect(app.variablesContrat['dureeContrat'], '3 ans ferme');

        app.selectContractDuration('  2 ans\r\nrenouvelable  ');
        expect(app.variablesContrat['dureeContrat'], '2 ans renouvelable');
      },
    );

    test(
      'contract signer helpers keep an empty initial value and normalize the selected value',
      () {
        expect(app.loadContractSigners({}), isEmpty);
        expect(
          app.loadContractSigners({
            'contractSigners': [
              '  Jean   Dupont  ',
              'Jean Dupont',
              '',
            ],
          }),
          ['Jean Dupont'],
        );

        app.ensureContractSignerSelection();
        expect(app.variablesContrat['nomSignataire'], '');

        app.contractSigners = ['Marie Martin'];
        app.variablesContrat['nomSignataire'] = '';
        app.ensureContractSignerSelection();
        expect(app.variablesContrat['nomSignataire'], 'Marie Martin');

        app.selectContractSigner('  Paul\r\nDurand  ');
        expect(app.variablesContrat['nomSignataire'], 'Paul Durand');
      },
    );
  });
}

Future<Directory> _createTempWorkspace(String name) async {
  final baseDir = Directory(
    'build${Platform.pathSeparator}test_unit',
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
