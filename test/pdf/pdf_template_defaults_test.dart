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

      final remarksIndex = template.indexOf('{{ annexe_texte }}');
      final imagesIndex = template.indexOf('{{ pieces_jointes }}');
      final complementsIndex = template.indexOf('{{ tarifs_complement }}');
      expect(remarksIndex, greaterThanOrEqualTo(0), reason: path);
      expect(imagesIndex, greaterThan(remarksIndex), reason: path);
      expect(complementsIndex, greaterThan(imagesIndex), reason: path);

      expect(() => validatePdfTemplate(template), returnsNormally,
          reason: path);
    }
  });
}
