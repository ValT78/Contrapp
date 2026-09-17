import 'package:contrapp/object/annex.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ContractAnnex', () {
    test('round trip preserves titles remarks and their order', () {
      final annex = ContractAnnex(
        title: 'Remarques générales',
        subtitles: [
          AnnexSubtitle(
            title: 'Exclusions',
            remarks: [
              AnnexRemark(text: 'Première'),
              AnnexRemark(text: 'Deuxième')
            ],
          ),
          AnnexSubtitle(title: 'Accès'),
        ],
      );

      final rebuilt = ContractAnnex.fromJson(annex.toJson());

      expect(rebuilt.title, 'Remarques générales');
      expect(rebuilt.subtitles.map((subtitle) => subtitle.title), [
        'Exclusions',
        'Accès',
      ]);
      expect(
        rebuilt.subtitles.first.remarks.map((remark) => remark.text),
        ['Première', 'Deuxième'],
      );
    });

    test('legacy scalar remarks remain readable', () {
      final annex = ContractAnnex.fromJson({
        'subtitles': [
          {
            'title': 'Historique',
            'remarks': ['Texte historique', null],
          },
        ],
      });

      expect(
        annex.subtitles.single.remarks.map((remark) => remark.text),
        ['Texte historique', ''],
      );
    });

    test('displayable content ignores empty remarks and subtitles', () {
      final annex = ContractAnnex(
        subtitles: [
          AnnexSubtitle(title: '   ', remarks: [AnnexRemark(text: '\n')]),
          AnnexSubtitle(title: 'Titre seul'),
          AnnexSubtitle(remarks: [AnnexRemark(text: 'Remarque seule')]),
        ],
      );

      expect(annex.displayableSubtitles, hasLength(2));
      expect(annex.displayableSubtitles.first.title, 'Titre seul');
      expect(
        annex.displayableSubtitles.last.displayableRemarks.single.text,
        'Remarque seule',
      );
    });

    test('subtitle and remark moves preserve boundaries', () {
      final first = AnnexSubtitle(title: 'A');
      final second = AnnexSubtitle(
        title: 'B',
        remarks: [AnnexRemark(text: '1'), AnnexRemark(text: '2')],
      );
      final annex = ContractAnnex(subtitles: [first, second]);

      annex.moveSubtitleUp(first);
      annex.moveSubtitleDown(second);
      expect(annex.subtitles, [first, second]);

      second.moveRemarkDown(second.remarks.first);
      expect(second.remarks.map((remark) => remark.text), ['2', '1']);
      second.moveRemarkDown(second.remarks.last);
      expect(second.remarks.map((remark) => remark.text), ['2', '1']);
    });

    test('invalid JSON produces an empty compatible annex', () {
      final annex = ContractAnnex.fromJson('invalid');

      expect(annex.title, isEmpty);
      expect(annex.subtitles, isEmpty);
    });
  });
}
