part of '../create_pdf.dart';

enum _TemplateCommandType {
  cover,
  finalOffer,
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
  });

  final int number;
  final String text;
}

class _TemplateCommand {
  const _TemplateCommand({
    required this.type,
    required this.arguments,
    required this.lineNumber,
    required this.sourceLine,
  });

  final _TemplateCommandType type;
  final List<String> arguments;
  final int lineNumber;
  final String sourceLine;
}

const Map<String, _TemplateCommandType> _commandAliases = {
  'cover': _TemplateCommandType.cover,
  'couverture': _TemplateCommandType.cover,
  'entetecontrat': _TemplateCommandType.cover,
  'finaloffer': _TemplateCommandType.finalOffer,
  'offrefinale': _TemplateCommandType.finalOffer,
  'tableauoffres': _TemplateCommandType.finalOffer,
  'tarifsetsignatures': _TemplateCommandType.finalOffer,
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
    final line = _TemplateLine(
      number: index + 1,
      text: rawLines[index],
    ); // Numéro de ligne pour les messages d'erreur plus clairs
    _validateTemplateLine(line); // Vérification de la syntaxe de chaque ligne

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
    );
    if (firstCommand?.type == _TemplateCommandType.cover) {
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
  );
}

_TemplateCommand _buildCommand(
  _TemplateCommandType type,
  List<String> arguments,
  int lineNumber,
  String lineText,
) {
  switch (type) {
    case _TemplateCommandType.cover:
    case _TemplateCommandType.finalOffer:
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
