import 'package:contrapp/create_pdf.dart';
import 'package:contrapp/pdf/pdf_template_exception.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PDF template parser', () {
    test('accepts variables commands aliases accents and page breaks', () {
      const template = '''
Client : {{ société }}
{{ matériels }}
{{ opérations }}
{{ planning }}
{{ annexe_texte }}
{{ pièces-jointes }}
{{ detail_prix }}
{{ signatures }}
{{ séparateur }}
{{ saut-de-page }}
{{ deux_cadres | **Gauche**<br>{{ date }} | Droite }}
''';

      expect(() => validatePdfTemplate(template), returnsNormally);
    });

    test('accepts a complete offer comparison table', () {
      const template = r'''
{{ tableau_offres }}
| Prestations | Essentiel | Priorité | Performance |
| --- | --- | --- | --- |
| Portail client | :non_inclus: | :inclus:<br>**Complet** | :vide: |
| Texte avec un \| interne | • | ✓ | :inclus: |
{{ /tableau_offres }}
''';

      expect(() => validatePdfTemplate(template), returnsNormally);
    });

    test('reports an unclosed mustache with line information', () {
      expect(
        () => validatePdfTemplate('Titre\nClient {{ entreprise }'),
        throwsA(
          isA<PdfTemplateException>()
              .having((error) => error.lineNumber, 'lineNumber', 2)
              .having((error) => error.lineText, 'lineText', contains('Client'))
              .having(
                (error) => error.suggestions,
                'suggestions',
                isNotEmpty,
              ),
        ),
      );
    });

    test('rejects an unknown variable with an actionable message', () {
      expect(
        () => validatePdfTemplate('Bonjour {{ variable_inconnue }}'),
        throwsA(
          isA<PdfTemplateException>()
              .having((error) => error.lineNumber, 'lineNumber', 1)
              .having(
                  (error) => error.message, 'message', contains('inconnue')),
        ),
      );
    });

    test('requires structural commands to be alone on their line', () {
      expect(
        () => validatePdfTemplate('Avant {{ equipements }} après'),
        throwsA(
          isA<PdfTemplateException>().having(
            (error) => error.message,
            'message',
            contains('seule sur sa ligne'),
          ),
        ),
      );
    });

    test('validates the exact argument count of two-text commands', () {
      for (final invalidTemplate in [
        '{{ deux_cadres | gauche }}',
        '{{ titre_couverture | | droite }}',
      ]) {
        expect(
          () => validatePdfTemplate(invalidTemplate),
          throwsA(isA<PdfTemplateException>()),
          reason: invalidTemplate,
        );
      }
    });

    test('accepts two or five offer pricing labels', () {
      expect(
        () => validatePdfTemplate('{{ tarifs_offres | mois | année }}'),
        returnsNormally,
      );
      expect(
        () => validatePdfTemplate(
          '{{ tarifs_offres | mois | année | Bronze | Argent | Or }}',
        ),
        returnsNormally,
      );
      expect(
        () => validatePdfTemplate(
          '{{ tarifs_offres | mois | année | incomplet }}',
        ),
        throwsA(isA<PdfTemplateException>()),
      );
    });

    test('keeps historical price-detail aliases compatible', () {
      expect(
        () => validatePdfTemplate(
          '{{ detail_prix }}\n{{ tarifs_complement }}\n{{ tarifs_options }}',
        ),
        returnsNormally,
      );
    });

    test('rejects parameters on the generated signature boxes', () {
      expect(
        () => validatePdfTemplate('{{ signatures | texte }}'),
        throwsA(isA<PdfTemplateException>()),
      );
    });

    test('rejects an offer table closed without an opening command', () {
      expect(
        () => validatePdfTemplate('{{ /tableau_offres }}'),
        throwsA(
          isA<PdfTemplateException>().having(
            (error) => error.message,
            'message',
            contains('sans ouverture'),
          ),
        ),
      );
    });

    test('rejects an unclosed offer table containing data', () {
      const template = '''
{{ tableau_offres }}
| A | B | C | D |
| --- | --- | --- | --- |
| Ligne | :vide: | :vide: | :vide: |
''';

      expect(
        () => validatePdfTemplate(template),
        throwsA(
          isA<PdfTemplateException>().having(
            (error) => error.message,
            'message',
            contains("n'est pas fermé"),
          ),
        ),
      );
    });

    test('requires four offer columns and a Markdown separator', () {
      const wrongColumns = '''
{{ tableau_offres }}
| A | B | C |
| --- | --- | --- |
| Ligne | Oui | Non |
{{ /tableau_offres }}
''';
      const wrongSeparator = '''
{{ tableau_offres }}
| A | B | C | D |
| x | x | x | x |
| Ligne | Oui | Non | Oui |
{{ /tableau_offres }}
''';

      expect(
        () => validatePdfTemplate(wrongColumns),
        throwsA(isA<PdfTemplateException>()),
      );
      expect(
        () => validatePdfTemplate(wrongSeparator),
        throwsA(
          isA<PdfTemplateException>().having(
            (error) => error.message,
            'message',
            contains('séparation Markdown'),
          ),
        ),
      );
    });

    test('requires at least one and at most eight offer rows', () {
      const emptyTable = '''
{{ tableau_offres }}
| A | B | C | D |
| --- | --- | --- | --- |
{{ /tableau_offres }}
''';
      final rows = List.generate(
        9,
        (index) => '| Ligne $index | :vide: | :vide: | :vide: |',
      ).join('\n');
      final oversizedTable = '''
{{ tableau_offres }}
| A | B | C | D |
| --- | --- | --- | --- |
$rows
{{ /tableau_offres }}
''';

      expect(
        () => validatePdfTemplate(emptyTable),
        throwsA(isA<PdfTemplateException>()),
      );
      expect(
        () => validatePdfTemplate(oversizedTable),
        throwsA(
          isA<PdfTemplateException>().having(
            (error) => error.message,
            'message',
            contains('plus de 8'),
          ),
        ),
      );
    });

    test('rejects unknown offer markers and page breaks inside a table', () {
      const unknownMarker = '''
{{ tableau_offres }}
| A | B | C | D |
| --- | --- | --- | --- |
| Ligne | :peut_etre: | :vide: | :vide: |
{{ /tableau_offres }}
''';
      const pageBreak = '''
{{ tableau_offres }}
| A | B | C | D |
| --- | --- | --- | --- |
{{ saut_de_page }}
{{ /tableau_offres }}
''';

      expect(
        () => validatePdfTemplate(unknownMarker),
        throwsA(
          isA<PdfTemplateException>().having(
            (error) => error.message,
            'message',
            contains('marqueur'),
          ),
        ),
      );
      expect(
        () => validatePdfTemplate(pageBreak),
        throwsA(
          isA<PdfTemplateException>().having(
            (error) => error.message,
            'message',
            contains('saut de page'),
          ),
        ),
      );
    });

    test('keeps historical cover and final-offer commands compatible', () {
      expect(
        () => validatePdfTemplate('{{ couverture }}\n{{ offre_finale }}'),
        returnsNormally,
      );
    });

    test('rejects removed on-call template commands', () {
      expect(
        () => validatePdfTemplate(
          '{{ astreinte_prix | Ancien supplément }}',
        ),
        throwsA(isA<PdfTemplateException>()),
      );
    });
  });
}
