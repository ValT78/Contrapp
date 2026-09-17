import 'dart:convert';
import 'dart:io';

import 'package:contrapp/main.dart' as app;
import 'package:contrapp/object/equipment.dart';
import 'package:contrapp/object/machine.dart';
import 'package:contrapp/object/operation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_workspace.dart';

void main() {
  setUp(() {
    app.contractorAddresses = [];
    app.contractDurations = [];
    app.contractSigners = [];
    app.oldContractPaths = {};
    app.equipToPick.equipList = [];
    app.equipInformations = [];
    app.resetAppData();
    app.equipPicked.equipList = [];
  });

  group('Saved reusable values', () {
    test('addresses are normalized deduplicated selected and persisted',
        () async {
      await inTestWorkspace('address_add', (directory) async {
        expect(
            await app.addContractorAddress(' Rue A\n84000 Avignon '), isTrue);
        expect(await app.addContractorAddress('Rue A | 84000 Avignon'), isTrue);

        expect(app.contractorAddresses, ['Rue A | 84000 Avignon']);
        expect(
          app.variablesContrat['adressePrestataire'],
          'Rue A | 84000 Avignon',
        );

        final persisted = jsonDecode(
          await File('default.contrapp').readAsString(),
        ) as Map<String, dynamic>;
        expect(persisted['contractorAddresses'], ['Rue A | 84000 Avignon']);
      });
    });

    test('empty reusable values are rejected without creating a file',
        () async {
      await inTestWorkspace('empty_values', (directory) async {
        expect(await app.addContractorAddress(' \n | '), isFalse);
        expect(await app.addContractDuration('   '), isFalse);
        expect(await app.addContractSigner('\r\n'), isFalse);
        expect(await File('default.contrapp').exists(), isFalse);
      });
    });

    test('removing selected values falls back to the first remaining value',
        () async {
      await inTestWorkspace('value_remove', (directory) async {
        app.contractorAddresses = ['Adresse A', 'Adresse B'];
        app.contractDurations = ['1 an', '3 ans'];
        app.contractSigners = ['Alice', 'Bob'];
        app.selectContractorAddress('Adresse B');
        app.selectContractDuration('3 ans');
        app.selectContractSigner('Bob');

        await app.removeContractorAddress('Adresse B');
        await app.removeContractDuration('3 ans');
        await app.removeContractSigner('Bob');

        expect(app.variablesContrat['adressePrestataire'], 'Adresse A');
        expect(app.variablesContrat['dureeContrat'], '1 an');
        expect(app.variablesContrat['nomSignataire'], 'Alice');
      });
    });

    test('favorites move to first position and unknown values are rejected',
        () async {
      await inTestWorkspace('value_favorites', (directory) async {
        app.contractorAddresses = ['A', 'B'];
        app.contractDurations = ['1 an', '2 ans'];
        app.contractSigners = ['Alice', 'Bob'];

        expect(await app.setDefaultContractorAddress('B'), isTrue);
        expect(await app.setDefaultContractDuration('2 ans'), isTrue);
        expect(await app.setDefaultContractSigner('Bob'), isTrue);
        expect(app.contractorAddresses, ['B', 'A']);
        expect(app.contractDurations, ['2 ans', '1 an']);
        expect(app.contractSigners, ['Bob', 'Alice']);

        expect(await app.setDefaultContractorAddress('Inconnue'), isFalse);
        expect(await app.setDefaultContractDuration('Inconnue'), isFalse);
        expect(await app.setDefaultContractSigner('Inconnu'), isFalse);
      });
    });
  });

  group('Paths and contract persistence', () {
    test('sanitizePathSegment blocks Windows separators and trailing dots', () {
      expect(
        app.sanitizePathSegment(' Client <A>/B\\C:*?" | ... '),
        'Client A B C',
      );
      expect(app.sanitizePathSegment(' ... ', fallback: 'Client'), 'Client');
    });

    test('empty company uses the Client directory fallback', () async {
      await inTestWorkspace('empty_client_path', (directory) async {
        app.variablesContrat['entreprise'] = '';
        app.variablesContrat['date'] = '01/02/2026';
        app.variablesContrat['versionContrat'] = 1;

        expect(app.contractClientDirectory().path,
            endsWith('${Platform.pathSeparator}Client'));
        expect(app.contractSaveFile().path, endsWith('.cntrt'));
      });
    });

    test('save removes legacy keys and synchronizes calendar entries',
        () async {
      await inTestWorkspace('save_normalization', (directory) async {
        app.variablesContrat['entreprise'] = 'Client';
        app.variablesContrat['date'] = '01/02/2026';
        app.variablesContrat['versionContrat'] = 1;
        app.variablesContrat['hasAstreinte'] = true;
        app.variablesContrat['montantAstreinte'] = 500;
        app.equipPicked.equipList = [
          Equipment(
            equipName: 'Centrale',
            operations: [Operation(operationName: 'Entretien')],
            machines: [Machine()],
          ),
        ];
        app.selectedCalendar = {
          'Obsolète': {'Jan': true},
        };

        await app.saveContract();

        final persisted = jsonDecode(
          await app.contractSaveFile().readAsString(),
        ) as Map<String, dynamic>;
        expect(persisted.containsKey('hasAstreinte'), isFalse);
        expect(persisted.containsKey('montantAstreinte'), isFalse);
        expect((persisted['selectedCalendar'] as Map).keys, ['Centrale']);
      });
    });

    test('CGV lookup is deterministic when several candidates exist', () async {
      await inTestWorkspace('cgv_lookup', (directory) async {
        await File('z-CGV.pdf').writeAsString('z');
        await File('A-cgv.txt').writeAsString('a');
        await File('unrelated.txt').writeAsString('x');

        expect(app.findRootCgvFile()?.path, endsWith('A-cgv.txt'));
      });
    });

    test('history trimming treats records without dates as oldest', () {
      app.oldContractPaths = {
        'sans_date': {'path': 'missing.cntrt'},
        for (int index = 0; index < app.maxRecentContractRecords; index++)
          'contract_$index': {
            'path': '$index.cntrt',
            'date': DateTime(2026, 1, 1)
                .add(Duration(days: index))
                .toIso8601String(),
          },
      };

      expect(app.trimRecentContractHistoric(), isTrue);
      expect(app.oldContractPaths, hasLength(app.maxRecentContractRecords));
      expect(app.oldContractPaths.containsKey('sans_date'), isFalse);
    });

    test('application config contains preferences but no current contract',
        () async {
      await inTestWorkspace('app_config_scope', (directory) async {
        app.variablesContrat['entreprise'] = 'Ne doit pas être persisté ici';
        app.contractDurations = ['3 ans'];

        await app.modifyApp();

        final persisted = jsonDecode(
          await File('default.contrapp').readAsString(),
        ) as Map<String, dynamic>;
        expect(persisted['contractDurations'], ['3 ans']);
        expect(persisted.containsKey('entreprise'), isFalse);
        expect(persisted.containsKey('selectedCalendar'), isFalse);
      });
    });

    test('application config loading is normalized and idempotent', () async {
      await inTestWorkspace('app_config_load', (directory) async {
        await File('default.contrapp').writeAsString(
          jsonEncode({
            'equipToPick': [
              {
                'equipName': 'Centrale',
                'operations': [],
                'machines': [],
              },
            ],
            'oldContractPaths': {
              'Contrat': {'path': 'test.cntrt', 'date': '2026-01-01'},
              'Entrée invalide': 'ignored',
            },
            'equipInformation': [12, 'Modèle'],
            'contractorAddresses': [' Rue A\nVille ', 'Rue A | Ville'],
            'contractDurations': [' 3  ans ', '3 ans'],
            'contractSigners': [' Alice ', 'Alice'],
          }),
        );

        await app.loadAppData();
        await app.loadAppData();

        expect(app.equipToPick.equipList, hasLength(1));
        expect(app.equipToPick.equipList.single.equipName, 'Centrale');
        expect(app.oldContractPaths.keys, ['Contrat']);
        expect(app.equipInformations, ['12', 'Modèle']);
        expect(app.contractorAddresses, ['Rue A | Ville']);
        expect(app.contractDurations, ['3 ans']);
        expect(app.contractSigners, ['Alice']);
      });
    });

    test('invalid application config leaves existing preferences intact',
        () async {
      await inTestWorkspace('invalid_app_config', (directory) async {
        app.contractDurations = ['Valeur existante'];
        await File('default.contrapp').writeAsString('{invalid');

        await app.loadAppData();

        expect(app.contractDurations, ['Valeur existante']);
      });
    });
  });
}
