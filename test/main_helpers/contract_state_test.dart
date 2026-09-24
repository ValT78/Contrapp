import 'package:contrapp/main.dart' as app;
import 'package:contrapp/object/complement.dart';
import 'package:contrapp/object/equipment.dart';
import 'package:contrapp/object/machine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    app.contractorAddresses = [];
    app.contractDurations = [];
    app.contractSigners = [];
    app.resetAppData();
    app.equipPicked.equipList = [];
  });

  group('Canonical prices', () {
    test('monetary indicators and formatting round to the nearest euro', () {
      app.customTva = 20;

      app.montantHT = 100.49;
      expect(app.montantHTNotifier.value, 100);
      expect(app.totalHTNotifier.value, 100);
      expect(app.montantTTCNotifier.value, 121);

      app.montantHT = 100.50;
      expect(app.montantHTNotifier.value, 101);
      expect(app.totalHTNotifier.value, 101);
      expect(app.montantTTCNotifier.value, 121);
      expect(app.formatEuroAmount(42.49), '42');
      expect(app.formatEuroAmount(42.50), '43');
      expect(app.formatDecimalNumber(20), '20');
      expect(app.formatDecimalNumber(20.5), '20,5');
    });

    test('machine prices round instead of always rounding upward', () {
      final machine = Machine(
        number: 1,
        visitsPerYear: 1,
        minutesExpected: 30,
      );
      app.tauxHoraire = 100.8;

      app.refreshMachineDerivedValues(machine);

      expect(machine.hoursExpectedNotifier.value, 0.5);
      expect(machine.priceNotifier.value, 50);
    });

    test('negative canonical values are clamped to zero', () {
      app.tauxHoraire = -10;
      app.montantHT = -20;
      app.customTva = -5;

      expect(app.tauxHoraire, 0);
      expect(app.montantHT, 0);
      expect(app.customTva, 0);
      expect(app.totalHT, 0);
      expect(app.montantTTC, 0);
    });

    test('complement services are included once in HT and TTC totals', () {
      app.montantHT = 1000;
      app.customTva = 20;
      app.contractComplement = ContractComplement(
        services: [
          ComplementService(name: 'Filtration', priceHt: 75.25),
          ComplementService(name: 'Déplacement', priceHt: 24.75),
          ComplementService(),
        ],
      );

      app.recomputeContractPriceTotals();

      expect(app.complementServicesTotalHt, 100);
      expect(app.complementBaseTotalHt, 1100);
      expect(app.complementBaseTotalTtc, 1320);
      expect(app.totalHTNotifier.value, 1100);
      expect(app.montantTTCNotifier.value, 1320);
    });

    test('option coefficients follow the commercial dependency rules', () {
      app.montantHT = 1000;
      app.customTva = 20;
      app.contractComplement = ContractComplement(
        option1: ComplementOption(title: 'Essentiel', coefficient: 110),
        option2: ComplementOption(title: 'Priorité', coefficient: 125),
        option3: ComplementOption(title: 'Performance', coefficient: 150),
      );
      app.recomputeContractPriceTotals();

      expect(app.calculateOptionTheoreticalSingleHt(1), 1000);
      expect(app.calculateOptionTheoreticalSingleHt(2), 1250);
      expect(app.calculateOptionTheoreticalSingleHt(3), 1500);
      expect(app.calculateOptionTheoreticalMonthlyHt(1), 91.67);
      expect(app.calculateOptionTheoreticalMonthlyHt(2), 114.58);
      expect(app.calculateOptionTheoreticalMonthlyHt(3), 137.5);
    });

    test('actual option prices override display only', () {
      app.montantHT = 1000;
      app.customTva = 20;
      app.contractComplement = ContractComplement(
        option2: ComplementOption(
          title: 'Priorité',
          coefficient: 125,
          actualSinglePriceHt: 1499,
          actualMonthlyPriceHt: 139,
        ),
      );

      expect(app.calculateOptionTheoreticalSingleHt(2), 1250);
      expect(app.calculateOptionTheoreticalMonthlyHt(2), 104.17);
      expect(app.calculateDisplayedOptionSingleHt(2), 1499);
      expect(app.calculateDisplayedOptionMonthlyHt(2), 139);
      expect(app.calculatePriceTtc(1499), 1798.8);
      expect(app.complementBaseTotalTtc, 1200);
    });

    test('incremental machine updates stay equal to a complete recomputation',
        () {
      final first = Machine(number: 2, visitsPerYear: 3, minutesExpected: 47);
      final second = Machine(number: 1, visitsPerYear: 2, minutesExpected: 61);
      app.equipPicked.equipList = [
        Equipment(equipName: 'Centrale', machines: [first, second]),
      ];
      app.tauxHoraire = 73.5;
      app.recomputeContractTotalsFromMachines();

      app.updateMachineAndContractTotals(
        first,
        number: 4,
        visitsPerYear: 2,
        minutesExpected: 33,
      );
      final incrementalHours = app.hoursOfWorkNotifier.value;
      final incrementalAmount = app.montantHT;

      app.recomputeContractTotalsFromMachines();

      expect(app.hoursOfWorkNotifier.value, incrementalHours);
      expect(app.montantHT, incrementalAmount);
    });
  });

  group('State compatibility', () {
    test('legacy image key migrates without changing order', () {
      app.variablesContrat
        ..remove('imageList')
        ..['attachList'] = ['first', 2, 'third'];

      app.ensureImageListStructure();

      expect(app.imageList, ['first', '2', 'third']);
      expect(app.variablesContrat.containsKey('attachList'), isFalse);
    });

    test('legacy on-call keys are ignored and removed', () {
      app.variablesContrat['hasAstreinte'] = true;
      app.variablesContrat['montantAstreinte'] = 500;
      app.montantHT = 100;

      app.removeLegacyOnCallData();
      app.recomputeContractPriceTotals();

      expect(app.variablesContrat.containsKey('hasAstreinte'), isFalse);
      expect(app.variablesContrat.containsKey('montantAstreinte'), isFalse);
      expect(app.totalHT, 100);
    });

    test('reset state contains every current persisted default', () {
      expect(app.variablesContrat, containsPair('imageList', <String>[]));
      expect(app.variablesContrat, contains('contractAnnex'));
      expect(app.variablesContrat, contains('contractComplement'));
      expect(app.variablesContrat, containsPair('customTva', 20.0));
      expect(app.variablesContrat, containsPair('versionContrat', 1));
      expect(app.variablesContrat.containsKey('hasAstreinte'), isFalse);
      expect(app.variablesContrat.containsKey('montantAstreinte'), isFalse);
    });
  });

  group('Contractor address normalization', () {
    test('normalizes separators and removes empty address lines', () {
      const source = '  Rue A \r\n  \n  84000 Avignon | Bâtiment B  ';

      expect(
        app.normalizeContractorAddress(source),
        'Rue A | 84000 Avignon | Bâtiment B',
      );
      expect(
        app.formatContractorAddressForContract(source),
        'Rue A\n84000 Avignon\nBâtiment B',
      );
      expect(
        app.formatContractorAddressInline(source),
        'Rue A, 84000 Avignon, Bâtiment B',
      );
    });

    test('loading addresses removes normalized duplicates and empty values',
        () {
      final addresses = app.loadContractorAddresses({
        'contractorAddresses': [
          'Rue A|84000 Avignon',
          ' Rue A | 84000 Avignon ',
          '',
          'Rue B',
        ],
      });

      expect(addresses, ['Rue A | 84000 Avignon', 'Rue B']);
    });
  });
}
