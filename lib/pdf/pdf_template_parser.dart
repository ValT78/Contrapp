part of '../create_pdf.dart';

enum _TemplateCommandType {
  cover,
  finalOffer,
  coverBrand,
  coverTitle,
  doubleBoxes,
  offerComparison,
  offerPricing,
  offerNote,
  offerTerms,
  equipment,
  operation,
  calendar,
  annexText,
  imageList,
  astreinteText,
  astreintePrice,
  complementPricing,
  twoColumns,
  boxes,
  separator,
  pageBreak,
}

class _TemplateLine {
  const _TemplateLine({
    required this.number,
    required this.text,
    this.blockLines = const <_TemplateLine>[],
  });

  final int number;
  final String text;
  final List<_TemplateLine> blockLines;
}

class _TemplateCommand {
  const _TemplateCommand({
    required this.type,
    required this.arguments,
    required this.lineNumber,
    required this.sourceLine,
    this.blockLines = const <_TemplateLine>[],
  });

  final _TemplateCommandType type;
  final List<String> arguments;
  final int lineNumber;
  final String sourceLine;
  final List<_TemplateLine> blockLines;
}

const Map<String, _TemplateCommandType> _commandAliases = {
  'cover': _TemplateCommandType.cover,
  'couverture': _TemplateCommandType.cover,
  'entetecontrat': _TemplateCommandType.cover,
  'finaloffer': _TemplateCommandType.finalOffer,
  'offrefinale': _TemplateCommandType.finalOffer,
  'tarifsetsignatures': _TemplateCommandType.finalOffer,
  'marquecouverture': _TemplateCommandType.coverBrand,
  'entetecouverture': _TemplateCommandType.coverBrand,
  'titrecouverture': _TemplateCommandType.coverTitle,
  'deuxcadres': _TemplateCommandType.doubleBoxes,
  'deuxboites': _TemplateCommandType.doubleBoxes,
  'tableauoffres': _TemplateCommandType.offerComparison,
  'tableaucomparatif': _TemplateCommandType.offerComparison,
  'comparatifoffres': _TemplateCommandType.offerComparison,
  'tarifsoffres': _TemplateCommandType.offerPricing,
  'grilletarifs': _TemplateCommandType.offerPricing,
  'noteoffres': _TemplateCommandType.offerNote,
  'conditionsoffres': _TemplateCommandType.offerTerms,
  'equipment': _TemplateCommandType.equipment,
  'equipement': _TemplateCommandType.equipment,
  'equipements': _TemplateCommandType.equipment,
  'materiel': _TemplateCommandType.equipment,
  'materiels': _TemplateCommandType.equipment,
  'operation': _TemplateCommandType.operation,
  'operations': _TemplateCommandType.operation,
  'calendar': _TemplateCommandType.calendar,
  'calendrier': _TemplateCommandType.calendar,
  'planning': _TemplateCommandType.calendar,
  'visites': _TemplateCommandType.calendar,
  'annexetexte': _TemplateCommandType.annexText,
  'annexetextes': _TemplateCommandType.annexText,
  'annexestexte': _TemplateCommandType.annexText,
  'annexestextes': _TemplateCommandType.annexText,
  'annexe': _TemplateCommandType.annexText,
  'annexes': _TemplateCommandType.annexText,
  'textannexe': _TemplateCommandType.annexText,
  'texteannexe': _TemplateCommandType.annexText,
  'textesannexes': _TemplateCommandType.annexText,
  'texteannexes': _TemplateCommandType.annexText,
  'imagelist': _TemplateCommandType.imageList,
  'image': _TemplateCommandType.imageList,
  'images': _TemplateCommandType.imageList,
  'attachlist': _TemplateCommandType.imageList,
  'piecejointe': _TemplateCommandType.imageList,
  'piecesjointes': _TemplateCommandType.imageList,
  'astreintetexte': _TemplateCommandType.astreinteText,
  'texteastreinte': _TemplateCommandType.astreinteText,
  'astreinteprice': _TemplateCommandType.astreintePrice,
  'astreinteprix': _TemplateCommandType.astreintePrice,
  'prixastreinte': _TemplateCommandType.astreintePrice,
  'complementpricing': _TemplateCommandType.complementPricing,
  'complementprix': _TemplateCommandType.complementPricing,
  'tarifscomplement': _TemplateCommandType.complementPricing,
  'tarifsoptions': _TemplateCommandType.complementPricing,
  'tab': _TemplateCommandType.twoColumns,
  'ligne': _TemplateCommandType.twoColumns,
  'deuxcolonnes': _TemplateCommandType.twoColumns,
  'twocolumns': _TemplateCommandType.twoColumns,
  'cadre': _TemplateCommandType.boxes,
  'cadres': _TemplateCommandType.boxes,
  'boite': _TemplateCommandType.boxes,
  'boites': _TemplateCommandType.boxes,
  'boxes': _TemplateCommandType.boxes,
  'separator': _TemplateCommandType.separator,
  'separateur': _TemplateCommandType.separator,
  'trait': _TemplateCommandType.separator,
  'barre': _TemplateCommandType.separator,
  'pagebreak': _TemplateCommandType.pageBreak,
  'sautdepage': _TemplateCommandType.pageBreak,
  'nouvellepage': _TemplateCommandType.pageBreak,
};

const Map<String, String> _variableAliases = {
  'entreprise': 'entreprise',
  'societe': 'entreprise',
  'client': 'entreprise',
  'adresse1': 'adresse1',
  'adresse2': 'adresse2',
  'adresseprestataire': 'adressePrestataire',
  'prestataireadresse': 'adressePrestataire',
  'adresseprestataireinline': 'adressePrestataireInline',
  'prestataireadresseligne': 'adressePrestataireInline',
  'prestataireadresseinline': 'adressePrestataireInline',
  'numerocontrat': 'numeroContrat',
  'numcontrat': 'numeroContrat',
  'capital': 'capital',
  'matricule': 'matricule',
  'montantht': 'montantHT',
  'totalht': 'totalHT',
  'customtva': 'customTva',
  'tva': 'customTva',
  'montantttc': 'montantTTC',
  'date': 'date',
  'dureecontrat': 'dureeContrat',
  'dureeducontrat': 'dureeContrat',
  'durationcontrat': 'dureeContrat',
  'nomsignataire': 'nomSignataire',
  'signataire': 'nomSignataire',
  'signatairecontrat': 'nomSignataire',
};

const List<String> _supportedVariables = [
  'entreprise',
  'adresse1',
  'adresse2',
  'adressePrestataire',
  'adressePrestataireInline',
  'numeroContrat',
  'capital',
  'matricule',
  'montantHT',
  'totalHT',
  'customTva',
  'montantTTC',
  'date',
  'dureeContrat',
  'nomSignataire',
  'cover',
  'couverture',
  'finalOffer',
  'offreFinale',
  'marqueCouverture',
  'titreCouverture',
  'deuxCadres',
  'tableauOffres',
  'tarifsOffres',
  'noteOffres',
  'conditionsOffres',
  'equipment',
  'operation',
  'calendar',
  'annexeTexte',
  'imageList',
  'hasAstreinte',
  'astreintePrice',
  'complementPricing',
  'twoColumns',
  'boxes',
  'separator',
  'pageBreak',
];

Future<List<List<_TemplateLine>>> _loadMarkdownTemplatePages() async {
  final templateFile = File('template.md');
  final markdownData = await templateFile.exists()
      ? await templateFile.readAsString()
      : await rootBundle.loadString('assets/template.md');
  return _parseTemplate(markdownData);
}

List<List<_TemplateLine>> _parseTemplate(String markdownData) {
  final normalizedMarkdown = markdownData
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n'); // Normalisation des sauts de ligne
  final rawLines = const LineSplitter().convert(
    normalizedMarkdown,
  ); // Split en lignes tout en conservant les numéros de ligne pour les erreurs
  final pages = <List<_TemplateLine>>[
    <_TemplateLine>[],
  ];

  for (int index = 0; index < rawLines.length; index++) {
    var line = _TemplateLine(
      number: index + 1,
      text: rawLines[index],
    ); // Numéro de ligne pour les messages d'erreur plus clairs

    if (_isOfferTableClosing(line.text)) {
      throw PdfTemplateException(
        'Template PDF : ligne ${line.number} - fermeture "{{ /tableau_offres }}" sans ouverture correspondante.',
        lineNumber: line.number,
        lineText: line.text,
        suggestions: const <String>[
          'Placez {{ tableau_offres }} avant les lignes du tableau.',
          'Supprimez cette fermeture si aucun tableau comparatif ne doit être affiché.',
        ],
      );
    }

    _validateTemplateLine(line); // Vérification de la syntaxe de chaque ligne

    if (_isOfferTableOpening(line.text)) {
      final blockLines = <_TemplateLine>[];
      var closingIndex = -1;

      for (int blockIndex = index + 1;
          blockIndex < rawLines.length;
          blockIndex++) {
        final blockLine = _TemplateLine(
          number: blockIndex + 1,
          text: rawLines[blockIndex],
        );
        _validateClosingBranckets(blockLine);
        if (_isOfferTableClosing(blockLine.text)) {
          closingIndex = blockIndex;
          break;
        }
        if (_isPageBreakLine(blockLine.text, blockLine.number)) {
          throw PdfTemplateException(
            'Template PDF : ligne ${blockLine.number} - un tableau d\'offres ne peut pas contenir de saut de page.',
            lineNumber: blockLine.number,
            lineText: blockLine.text,
            suggestions: const <String>[
              'Placez {{ /tableau_offres }} avant {{ saut_de_page }}.',
            ],
          );
        }
        blockLines.add(blockLine);
      }

      if (closingIndex < 0) {
        if (blockLines.every((blockLine) => blockLine.text.trim().isEmpty)) {
          // Compatibilité avec l'ancien alias autonome de {{ offre_finale }}.
          // Dès qu'un contenu suit, l'absence de fermeture reste une erreur.
          line = _TemplateLine(
            number: line.number,
            text: '{{ offre_finale }}',
          );
        } else {
          throw PdfTemplateException(
            'Template PDF : ligne ${line.number} - le bloc "{{ tableau_offres }}" n\'est pas fermé.',
            lineNumber: line.number,
            lineText: line.text,
            suggestions: const <String>[
              'Ajoutez {{ /tableau_offres }} après la dernière ligne du tableau.',
            ],
          );
        }
      } else {
        _parseOfferTable(blockLines, line.number);
        line = _TemplateLine(
          number: line.number,
          text: line.text,
          blockLines: List<_TemplateLine>.unmodifiable(blockLines),
        );
        index = closingIndex;
      }
    }

    if (_isPageBreakLine(line.text, line.number)) {
      // Si commande de saut de page, on démarre une nouvelle page
      pages.add(<_TemplateLine>[]);
      continue;
    }

    pages.last.add(
      line,
    ); // Sinon, on ajoute la ligne à la page courante (on utilise un multi-page, donc pas de vérification s'il y a la place)
  }

  for (final page in pages) {
    final firstContentIndex =
        page.indexWhere((line) => line.text.trim().isNotEmpty);
    if (firstContentIndex <= 0) continue;

    final firstContent = page[firstContentIndex];
    final firstCommand = _parseTemplateCommand(
      firstContent.text.trim(),
      firstContent.number,
      lineText: firstContent.text,
      blockLines: firstContent.blockLines,
    );
    if (firstCommand?.type == _TemplateCommandType.cover ||
        firstCommand?.type == _TemplateCommandType.coverBrand) {
      page.removeRange(0, firstContentIndex);
    }
  }

  return pages;
}

void _validateTemplateLine(_TemplateLine line) {
  _validateClosingBranckets(line);

  final trimmed = line.text.trim();
  if (trimmed.isEmpty) {
    return;
  }

  final templateCommand = _parseTemplateCommand(
    trimmed,
    line.number,
    lineText: line.text,
    blockLines: line.blockLines,
  ); // Renvoie la commande et ses arguments correctement parsés
  if (templateCommand != null) {
    return;
  }

  _validateInlineVariables(line);
}

void _validateClosingBranckets(_TemplateLine line) {
  final mustacheOpenCount = RegExp(r'\{\{').allMatches(line.text).length;
  final mustacheCloseCount = RegExp(r'\}\}').allMatches(line.text).length;
  if (mustacheOpenCount != mustacheCloseCount) {
    throw PdfTemplateException(
      'Template PDF : ligne ${line.number} - les accolades "{{ ... }}" ne sont pas fermées correctement.',
      lineNumber: line.number,
      lineText: line.text,
      suggestions: const <String>[
        'Chaque ouverture "{{" doit avoir une fermeture "}}".',
        'Exemple correct : {{ entreprise }}',
      ],
    );
  }
}

void _validateInlineVariables(_TemplateLine line) {
  for (final match
      in RegExp(r'\{\{\s*([^{}]+?)\s*\}\}').allMatches(line.text)) {
    final rawToken = match.group(1)!;
    if (_resolveVariableKey(rawToken) != null) {
      continue;
    }

    if (_resolveCommandType(rawToken) != null) {
      throw PdfTemplateException(
        'Template PDF : ligne ${line.number} - la commande "{{ ${rawToken.trim()} }}" doit être seule sur sa ligne.',
        lineNumber: line.number,
        lineText: line.text,
        suggestions: <String>[
          'Placez cette commande sur une ligne séparée, sans autre texte avant ou après.',
          'Gardez une ligne vide avant ou après si cela rend le modèle plus lisible.',
        ],
      );
    }

    throw _unknownVariableException(rawToken, line.number, line.text);
  }
}

_TemplateCommand? _parseTemplateCommand(
  String trimmedLine,
  int lineNumber, {
  String? lineText,
  List<_TemplateLine> blockLines = const <_TemplateLine>[],
}) {
  final match = RegExp(r'^\{\{\s*(.*?)\s*\}\}$').firstMatch(trimmedLine);
  if (match == null) {
    return null; // Aucune commande à cette ligne
  }

  final commandContent = match.group(1)!.trim();
  if (commandContent.isEmpty) {
    throw PdfTemplateException(
      'Template PDF : ligne $lineNumber - accolade vide. Utilisez par exemple {{ entreprise }} ou {{ equipements }}.',
      lineNumber: lineNumber,
      lineText: lineText ?? trimmedLine,
      suggestions: const <String>[
        'Ajoutez le nom d\'une variable ou d\'une commande entre les accolades.',
        'Exemples corrects : {{ entreprise }} ou {{ equipements }}',
      ],
    );
  }

  final parts = commandContent.split('|').map((part) => part.trim()).toList();
  final commandType = _resolveCommandType(
    parts.first,
  ); // On cherche le vrai nom de la commande (sans alias et normalisé)

  if (commandType == null) {
    if (parts.length > 1) {
      throw _unknownCommandException(
          parts.first, lineNumber, lineText ?? trimmedLine);
    }
    return null;
  }

  return _buildCommand(
    commandType,
    parts.skip(1).toList(),
    lineNumber,
    lineText ?? trimmedLine,
    blockLines,
  );
}

_TemplateCommand _buildCommand(
  _TemplateCommandType type,
  List<String> arguments,
  int lineNumber,
  String lineText,
  List<_TemplateLine> blockLines,
) {
  switch (type) {
    case _TemplateCommandType.cover:
    case _TemplateCommandType.finalOffer:
    case _TemplateCommandType.offerComparison:
    case _TemplateCommandType.equipment:
    case _TemplateCommandType.operation:
    case _TemplateCommandType.calendar:
    case _TemplateCommandType.annexText:
    case _TemplateCommandType.imageList:
    case _TemplateCommandType.complementPricing:
    case _TemplateCommandType.separator:
    case _TemplateCommandType.pageBreak:
      if (arguments.any((argument) => argument.isNotEmpty)) {
        throw PdfTemplateException(
          'Template PDF : ligne $lineNumber - cette commande ne doit pas avoir de paramètre.',
          lineNumber: lineNumber,
          lineText: lineText,
          suggestions: const <String>[
            'Supprimez le texte placé après le caractère "|".',
            'Exemples corrects : {{ equipements }}, {{ operations }}, {{ calendrier }}',
          ],
        );
      }
      return _TemplateCommand(
        type: type,
        arguments: const [],
        lineNumber: lineNumber,
        sourceLine: lineText,
        blockLines: blockLines,
      );
    case _TemplateCommandType.coverBrand:
    case _TemplateCommandType.coverTitle:
    case _TemplateCommandType.doubleBoxes:
    case _TemplateCommandType.offerPricing:
      if (arguments.length != 2 ||
          arguments.any((argument) => argument.isEmpty)) {
        final commandName = switch (type) {
          _TemplateCommandType.coverBrand => 'marque_couverture',
          _TemplateCommandType.coverTitle => 'titre_couverture',
          _TemplateCommandType.doubleBoxes => 'deux_cadres',
          _TemplateCommandType.offerPricing => 'tarifs_offres',
          _ => '',
        };
        throw PdfTemplateException(
          'Template PDF : ligne $lineNumber - la commande $commandName attend exactement 2 textes séparés par "|".',
          lineNumber: lineNumber,
          lineText: lineText,
          suggestions: <String>[
            'Exemple : {{ $commandName | texte de gauche | texte de droite }}',
            'Utilisez <br> pour revenir à la ligne dans un texte.',
            'Entourez une ligne de ** pour l\'afficher en gros et en gras.',
          ],
        );
      }
      _validateTextArguments(arguments, lineNumber, lineText);
      _validateSimpleFormatting(arguments, lineNumber, lineText);
      return _TemplateCommand(
        type: type,
        arguments: List<String>.unmodifiable(arguments),
        lineNumber: lineNumber,
        sourceLine: lineText,
      );
    case _TemplateCommandType.offerNote:
    case _TemplateCommandType.offerTerms:
      if (arguments.length != 1 || arguments.first.isEmpty) {
        final commandName = type == _TemplateCommandType.offerNote
            ? 'note_offres'
            : 'conditions_offres';
        throw PdfTemplateException(
          'Template PDF : ligne $lineNumber - la commande $commandName attend exactement 1 texte après "|".',
          lineNumber: lineNumber,
          lineText: lineText,
          suggestions: <String>[
            'Exemple : {{ $commandName | texte à afficher }}',
            'Le texte peut contenir des variables, <br> et **texte en gras**.',
          ],
        );
      }
      _validateTextArguments(arguments, lineNumber, lineText);
      _validateSimpleFormatting(arguments, lineNumber, lineText);
      return _TemplateCommand(
        type: type,
        arguments: <String>[arguments.first],
        lineNumber: lineNumber,
        sourceLine: lineText,
      );
    case _TemplateCommandType.astreinteText:
      if (arguments.length < 2 ||
          arguments[0].isEmpty ||
          arguments[1].isEmpty) {
        throw PdfTemplateException(
          'Template PDF : ligne $lineNumber - la commande astreinte_texte attend 2 textes : {{ astreinte_texte | texte si oui | texte si non }}.',
          lineNumber: lineNumber,
          lineText: lineText,
          suggestions: const <String>[
            'Gardez deux textes séparés par le caractère "|".',
            'Le premier texte est affiché si l\'astreinte est choisie, le second sinon.',
          ],
        );
      }
      _validateTextArguments(arguments.take(2).toList(), lineNumber, lineText);
      return _TemplateCommand(
        type: type,
        arguments: arguments.take(2).toList(),
        lineNumber: lineNumber,
        sourceLine: lineText,
      );
    case _TemplateCommandType.astreintePrice:
      if (arguments.isEmpty || arguments.first.isEmpty) {
        throw PdfTemplateException(
          'Template PDF : ligne $lineNumber - la commande astreinte_prix attend 1 libellé : {{ astreinte_prix | Supplément astreinte }}.',
          lineNumber: lineNumber,
          lineText: lineText,
          suggestions: const <String>[
            'Ajoutez le libellé qui doit apparaître avant le prix.',
            'Exemple correct : {{ astreinte_prix | Supplément astreinte }}',
          ],
        );
      }
      _validateTextArguments([arguments.first], lineNumber, lineText);
      return _TemplateCommand(
        type: type,
        arguments: [arguments.first],
        lineNumber: lineNumber,
        sourceLine: lineText,
      );
    case _TemplateCommandType.twoColumns:
      if (arguments.length < 2 ||
          arguments[0].isEmpty ||
          arguments[1].isEmpty) {
        throw PdfTemplateException(
          'Template PDF : ligne $lineNumber - la commande ligne attend 2 textes : {{ ligne | texte de gauche | texte de droite }}.',
          lineNumber: lineNumber,
          lineText: lineText,
          suggestions: const <String>[
            'Renseignez le texte de gauche et le texte de droite.',
            'Exemple correct : {{ ligne | Date : .......... | Date : {{ date }} }}',
          ],
        );
      }
      _validateTextArguments(arguments, lineNumber, lineText);
      return _TemplateCommand(
        type: type,
        arguments: arguments,
        lineNumber: lineNumber,
        sourceLine: lineText,
      );
    case _TemplateCommandType.boxes:
      if (arguments.length < 2 ||
          arguments.any((argument) => argument.isEmpty)) {
        throw PdfTemplateException(
          'Template PDF : ligne $lineNumber - la commande cadres attend au moins 2 textes : {{ cadres | gauche | droite }}.',
          lineNumber: lineNumber,
          lineText: lineText,
          suggestions: const <String>[
            'Ajoutez au moins deux textes, séparés par le caractère "|".',
            'Chaque texte vide entre deux séparateurs doit être complété ou supprimé.',
          ],
        );
      }
      _validateTextArguments(arguments, lineNumber, lineText);
      return _TemplateCommand(
        type: type,
        arguments: arguments,
        lineNumber: lineNumber,
        sourceLine: lineText,
      );
  }
}

bool _isOfferTableOpening(String line) {
  final match = RegExp(r'^\{\{\s*([^{}]+?)\s*\}\}$').firstMatch(line.trim());
  if (match == null) return false;
  return _normalizeToken(match.group(1)!) == 'tableauoffres';
}

bool _isOfferTableClosing(String line) {
  final match =
      RegExp(r'^\{\{\s*/\s*([^{}]+?)\s*\}\}$').firstMatch(line.trim());
  if (match == null) return false;
  return _normalizeToken(match.group(1)!) == 'tableauoffres';
}

class _OfferTableData {
  const _OfferTableData({required this.headers, required this.rows});

  final List<String> headers;
  final List<List<String>> rows;
}

_OfferTableData _parseOfferTable(
  List<_TemplateLine> blockLines,
  int openingLineNumber,
) {
  final contentLines = blockLines
      .where((line) => line.text.trim().isNotEmpty)
      .toList(growable: false);
  if (contentLines.length < 3) {
    throw PdfTemplateException(
      'Template PDF : ligne $openingLineNumber - le tableau d\'offres doit contenir un en-tête, une séparation et au moins une prestation.',
      lineNumber: openingLineNumber,
      lineText: '{{ tableau_offres }}',
      suggestions: const <String>[
        'Chaque ligne doit contenir 4 cellules séparées par "|".',
        'Consultez l\'aide du modèle PDF pour copier un exemple complet.',
      ],
    );
  }

  final parsedLines =
      contentLines.map(_splitOfferTableLine).toList(growable: false);
  final separator = parsedLines[1];
  if (separator.any(
    (cell) => !RegExp(r'^:?-{3,}:?$').hasMatch(cell.trim()),
  )) {
    final line = contentLines[1];
    throw PdfTemplateException(
      'Template PDF : ligne ${line.number} - la deuxième ligne du tableau doit être une séparation Markdown.',
      lineNumber: line.number,
      lineText: line.text,
      suggestions: const <String>[
        'Utilisez : | --- | --- | --- | --- |',
      ],
    );
  }

  final rows = <List<String>>[];
  for (int index = 0; index < parsedLines.length; index++) {
    if (index == 1) continue;
    final cells = parsedLines[index];
    final sourceLine = contentLines[index];
    for (final cell in cells) {
      _validateTextArguments(
          <String>[cell], sourceLine.number, sourceLine.text);
      _validateSimpleFormatting(
          <String>[cell], sourceLine.number, sourceLine.text);
      _validateOfferMarker(cell, sourceLine);
    }
    if (index > 1) rows.add(cells);
  }

  if (rows.length > 8) {
    final line = contentLines.last;
    throw PdfTemplateException(
      'Template PDF : ligne ${line.number} - le tableau d\'offres contient plus de 8 prestations et risque de dépasser la page.',
      lineNumber: line.number,
      lineText: line.text,
      suggestions: const <String>[
        'Regroupez les prestations proches pour conserver le tableau sur une page.',
      ],
    );
  }

  return _OfferTableData(
    headers: List<String>.unmodifiable(parsedLines.first),
    rows: List<List<String>>.unmodifiable(rows),
  );
}

List<String> _splitOfferTableLine(_TemplateLine line) {
  final trimmed = line.text.trim();
  if (!trimmed.startsWith('|') || !trimmed.endsWith('|')) {
    throw PdfTemplateException(
      'Template PDF : ligne ${line.number} - une ligne du tableau d\'offres doit commencer et finir par "|".',
      lineNumber: line.number,
      lineText: line.text,
      suggestions: const <String>[
        'Exemple : | Prestation | Offre 1 | Offre 2 | Offre 3 |',
      ],
    );
  }

  final protectedPipes = trimmed.replaceAll(r'\|', '\u0000');
  final cells = protectedPipes
      .substring(1, protectedPipes.length - 1)
      .split('|')
      .map((cell) => cell.replaceAll('\u0000', '|').trim())
      .toList(growable: false);
  if (cells.length != 4) {
    throw PdfTemplateException(
      'Template PDF : ligne ${line.number} - le tableau d\'offres attend 4 cellules, mais ${cells.length} ont été trouvées.',
      lineNumber: line.number,
      lineText: line.text,
      suggestions: const <String>[
        'Gardez une colonne Prestations et trois colonnes d\'offres.',
        'Pour afficher le caractère | dans une cellule, écrivez \\|.',
      ],
    );
  }
  return cells;
}

void _validateSimpleFormatting(
  List<String> arguments,
  int lineNumber,
  String lineText,
) {
  for (final argument in arguments) {
    if (RegExp(r'\*\*').allMatches(argument).length.isOdd) {
      throw PdfTemplateException(
        'Template PDF : ligne $lineNumber - une mise en gras "** ... **" n\'est pas fermée.',
        lineNumber: lineNumber,
        lineText: lineText,
        suggestions: const <String>[
          'Entourez toute la ligne concernée : **texte en gros et en gras**.',
          'Utilisez <br> entre deux lignes d\'une même cellule ou d\'un même cadre.',
        ],
      );
    }
  }
}

void _validateOfferMarker(String cell, _TemplateLine line) {
  for (final match in RegExp(r':[a-zA-Z_]+:').allMatches(cell)) {
    final marker = _normalizeToken(match.group(0)!.replaceAll(':', ''));
    if (const <String>{'inclus', 'noninclus', 'vide'}.contains(marker)) {
      continue;
    }
    throw PdfTemplateException(
      'Template PDF : ligne ${line.number} - le marqueur "${match.group(0)}" est inconnu.',
      lineNumber: line.number,
      lineText: line.text,
      suggestions: const <String>[
        'Marqueurs disponibles : :inclus:, :non_inclus: et :vide:.',
        'Les symboles sont dessinés automatiquement dans le PDF.',
      ],
    );
  }
}

void _validateTextArguments(
  List<String> arguments,
  int lineNumber,
  String lineText,
) {
  for (final argument in arguments) {
    final line = _TemplateLine(number: lineNumber, text: lineText);
    _validateClosingBranckets(line);
    for (final match
        in RegExp(r'\{\{\s*([^{}]+?)\s*\}\}').allMatches(argument)) {
      final rawToken = match.group(1)!;
      if (_resolveVariableKey(rawToken) != null) {
        continue;
      }

      if (_resolveCommandType(rawToken) != null) {
        throw PdfTemplateException(
          'Template PDF : ligne $lineNumber - la commande "{{ ${rawToken.trim()} }}" doit être seule sur sa ligne.',
          lineNumber: lineNumber,
          lineText: lineText,
          suggestions: <String>[
            'Dans un paramètre de commande, utilisez uniquement du texte ou des variables simples.',
            'Placez les commandes comme {{ equipements }} ou {{ calendrier }} seules sur leur propre ligne.',
          ],
        );
      }

      throw _unknownVariableException(rawToken, lineNumber, lineText);
    }
  }
}

bool _isPageBreakLine(String line, int lineNumber) {
  final trimmed = line.trim();
  final command = _parseTemplateCommand(trimmed, lineNumber, lineText: line);
  return command?.type == _TemplateCommandType.pageBreak;
}

String _normalizeToken(String value) {
  final trimmed = removeDiacritics(value).toLowerCase().trim();
  return trimmed.replaceAll(RegExp(r'[\s_\-]+'), '');
}

_TemplateCommandType? _resolveCommandType(String rawToken) {
  return _commandAliases[_normalizeToken(rawToken)];
}

String? _resolveVariableKey(String rawToken) {
  final normalizedToken = _normalizeToken(rawToken);
  return _variableAliases[normalizedToken];
}

PdfTemplateException _unknownVariableException(
  String rawToken,
  int lineNumber,
  String lineText,
) {
  return PdfTemplateException(
    'Template PDF : ligne $lineNumber - variable "${rawToken.trim()}" inconnue. Variables disponibles : ${_supportedVariables.join(', ')}.',
    lineNumber: lineNumber,
    lineText: lineText,
    suggestions: const <String>[
      'Vérifiez l\'orthographe de la variable entre les accolades.',
      'Variables fréquentes : {{ entreprise }}, {{ adresse1 }}, {{ numeroContrat }}, {{ date }}, {{ montantHT }}',
      'Les accents, espaces, tirets et underscores sont tolérés pour les noms connus, mais le nom doit correspondre à une variable disponible.',
    ],
  );
}

PdfTemplateException _unknownCommandException(
  String rawToken,
  int lineNumber,
  String lineText,
) {
  return PdfTemplateException(
    'Template PDF : ligne $lineNumber - commande "${rawToken.trim()}" inconnue. Exemple : {{ equipements }}.',
    lineNumber: lineNumber,
    lineText: lineText,
    suggestions: const <String>[
      'Vérifiez l\'orthographe de la commande avant le premier caractère "|".',
      'Commandes fréquentes : {{ equipements }}, {{ operations }}, {{ calendrier }}, {{ annexe_texte }}, {{ pieces_jointes }}',
    ],
  );
}
