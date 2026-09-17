import 'package:contrapp/object/complement.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ContractComplement JSON compatibility', () {
    test('round trip preserves services options and actual prices', () {
      final complement = ContractComplement(
        services: [ComplementService(name: 'Filtration', priceHt: 45.5)],
        option1: ComplementOption(
          title: 'Base',
          coefficient: 110,
          actualSinglePriceTtc: 900,
          actualMonthlyPriceTtc: 80,
        ),
      );

      final rebuilt = ContractComplement.fromJson(complement.toJson());

      expect(rebuilt.services.single.name, 'Filtration');
      expect(rebuilt.services.single.priceHt, 45.5);
      expect(rebuilt.option1.title, 'Base');
      expect(rebuilt.option1.coefficient, 110);
      expect(rebuilt.option1.actualSinglePriceTtc, 900);
      expect(rebuilt.option1.actualMonthlyPriceTtc, 80);
    });

    test('missing options receive the commercial defaults', () {
      final complement = ContractComplement.fromJson({});

      expect(complement.option1.title, 'Essentiel');
      expect(complement.option2.title, 'Priorité');
      expect(complement.option3.title, 'Performance');
      expect(
        [
          complement.option1.coefficient,
          complement.option2.coefficient,
          complement.option3.coefficient,
        ],
        [100, 100, 100],
      );
    });

    test('decimal commas are accepted and negative values are clamped', () {
      final complement = ContractComplement.fromJson({
        'services': [
          {'name': 'Positive', 'priceHt': '12,5'},
          {'name': 'Negative', 'priceHt': -8},
        ],
        'option1': {
          'coefficient': '-25',
          'actualSinglePriceTtc': '-1',
          'actualMonthlyPriceTtc': '',
        },
      });

      expect(complement.services.first.priceHt, 12.5);
      expect(complement.services.last.priceHt, 0);
      expect(complement.option1.coefficient, 0);
      expect(complement.option1.actualSinglePriceTtc, 0);
      expect(complement.option1.actualMonthlyPriceTtc, isNull);
    });

    test('later assignments cannot introduce negative prices or coefficients',
        () {
      final service = ComplementService(priceHt: 10);
      final option = ComplementOption(
        title: 'Essentiel',
        coefficient: 100,
        actualSinglePriceTtc: 120,
        actualMonthlyPriceTtc: 12,
      );

      service.priceHt = -1;
      option.coefficient = -1;
      option.actualSinglePriceTtc = -1;
      option.actualMonthlyPriceTtc = -1;

      expect(service.priceHt, 0);
      expect(option.coefficient, 0);
      expect(option.actualSinglePriceTtc, 0);
      expect(option.actualMonthlyPriceTtc, 0);
    });

    test('displayable services retain name-only and price-only lines', () {
      final empty = ComplementService();
      final named = ComplementService(name: 'Nom seul');
      final priced = ComplementService(priceHt: 10);
      final complement = ContractComplement(services: [empty, named, priced]);

      expect(complement.displayableServices, [named, priced]);
    });

    test('invalid JSON produces an empty compatible complement', () {
      final complement = ContractComplement.fromJson(false);

      expect(complement.services, isEmpty);
      expect(complement.option1.title, 'Essentiel');
    });
  });
}
