import 'dart:io';

import 'package:contrapp/create_pdf.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('default PDF templates include dates signatures and complements', () {
    for (final path in <String>['template.md', 'assets/template.md']) {
      final template = File(path).readAsStringSync();

      expect(
        template,
        contains('Date du contrat : {{ date }}'),
        reason: path,
      );
      expect(template, contains('{{ signatures }}'), reason: path);

      expect(template, contains('{{ annexe_texte }}'), reason: path);
      expect(template, contains('{{ pieces_jointes }}'), reason: path);
      expect(template, contains('{{ detail_prix }}'), reason: path);
      expect(template, isNot(contains('{{ tarifs_complement }}')),
          reason: path);
      final priceDetailsIndex = template.indexOf('{{ detail_prix }}');
      final offerTableIndex = template.indexOf('{{ tableau_offres }}');
      expect(offerTableIndex, greaterThan(priceDetailsIndex), reason: path);
      expect(
        template.lastIndexOf('{{ saut_de_page }}', priceDetailsIndex),
        greaterThanOrEqualTo(0),
        reason: path,
      );
      expect(
        template,
        contains('| Essentiel | Priorité | Performance }}'),
        reason: path,
      );

      expect(() => validatePdfTemplate(template), returnsNormally,
          reason: path);
    }
  });
}
