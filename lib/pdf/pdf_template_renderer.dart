part of '../create_pdf.dart';

// Paramètres de composition propres au renderer. Ils ne portent ni les règles
// tarifaires, ni la syntaxe du template, qui ont chacune leur propriétaire.
const int _attachmentsPerRow = 2;
const int _contractOptionCount = 3;
const List<int> _contractOptionIndexes = <int>[1, 2, 3];
const double _attachmentImageWidth = 245;
const double _attachmentImageHeight = 315;
const double _offerTableFirstColumnWidth = 116;
const double _complementOptionsFirstColumnWidth = 118;
const double _twoColumnGap = 36;

// Les pages sont validées par le parser en amont. Le renderer filtre ensuite
// celles dont toutes les commandes conditionnelles ne produisent aucun contenu.
void _addTemplatePagesToPdf(
  pw.Document pdf,
  List<List<_TemplateLine>> markdownPages,
  _PdfTemplatePageThemes pageThemes,
  _PdfTemplateStyles styles,
  _PdfTemplateAssets assets,
) {
  if (markdownPages.length <= 2) {
    throw const PdfTemplateException(
      "Template PDF : trop peu d'éléments dans le template pour générer un PDF",
      suggestions: <String>[
        'Vérifiez que le modèle contient plusieurs parties séparées par {{ saut_de_page }}.',
        'Le modèle doit contenir au minimum une première page, une ou plusieurs pages de contenu et une page de signature.',
      ],
    );
  }

  final visiblePages = markdownPages
      .where(_templatePageHasVisibleContent)
      .toList(growable: false);

  for (int i = 0; i < visiblePages.length; i++) {
    pdf.addPage(
      pw.MultiPage(
        maxPages: 200,
        pageTheme:
            i == 0 ? pageThemes.firstPageTheme : pageThemes.mainPageTheme,
        footer: (pw.Context context) => _buildPageFooter(
          assets,
          visible: true,
        ),
        build: (pw.Context context) {
          return _markdownToWidget(visiblePages[i], styles, assets);
        },
      ),
    );
  }
}

pw.Widget _buildPageFooter(
  _PdfTemplateAssets assets, {
  required bool visible,
}) {
  final footerWidth = PdfPageFormat.a4.width - 72;
  final footerHeight = assets.footerImage.height! /
      (assets.footerImage.width as num) *
      footerWidth;

  if (!visible) {
    return pw.SizedBox(width: double.infinity, height: footerHeight);
  }

  return pw.Container(
    width: double.infinity,
    alignment: pw.Alignment.bottomCenter,
    padding: const pw.EdgeInsets.only(bottom: 4),
    child: pw.Image(
      assets.footerImage,
      width: footerWidth,
      fit: pw.BoxFit.contain,
    ),
  );
}

bool _templatePageHasVisibleContent(List<_TemplateLine> lines) {
  for (final line in lines) {
    final trimmed = line.text.trim();
    if (trimmed.isEmpty) continue;

    final command = _parseTemplateCommand(
      trimmed,
      line.number,
      lineText: line.text,
      blockLines: line.blockLines,
    );
    if (command == null) return true;

    switch (command.type) {
      case _TemplateCommandType.annexText:
        if (contractAnnex.displayableSubtitles.isNotEmpty) return true;
        break;
      case _TemplateCommandType.imageList:
        if (imageList.isNotEmpty) return true;
        break;
      case _TemplateCommandType.astreintePrice:
        if (variablesContrat['hasAstreinte'] == true) return true;
        break;
      case _TemplateCommandType.calendar:
        if (selectedCalendar.isNotEmpty) return true;
        break;
      case _TemplateCommandType.operation:
      case _TemplateCommandType.equipment:
        if ((variablesContrat['equipPicked'] as List<dynamic>).isNotEmpty) {
          return true;
        }
        break;
      case _TemplateCommandType.pageBreak:
        break;
      case _TemplateCommandType.cover:
      case _TemplateCommandType.finalOffer:
      case _TemplateCommandType.coverBrand:
      case _TemplateCommandType.coverTitle:
      case _TemplateCommandType.doubleBoxes:
      case _TemplateCommandType.offerComparison:
      case _TemplateCommandType.offerPricing:
      case _TemplateCommandType.offerNote:
      case _TemplateCommandType.offerTerms:
      case _TemplateCommandType.astreinteText:
      case _TemplateCommandType.complementPricing:
      case _TemplateCommandType.twoColumns:
      case _TemplateCommandType.boxes:
      case _TemplateCommandType.separator:
        return true;
    }
  }

  return false;
}

List<pw.Widget> _markdownToWidget(
  List<_TemplateLine> markdownLines,
  _PdfTemplateStyles styles,
  _PdfTemplateAssets assets,
) {
  // Les commandes sont reconnues avant Markdown pour préserver leur syntaxe et
  // leur numéro de ligne dans les éventuels messages d'erreur.
  return markdownLines.expand<pw.Widget>((line) {
    final trimmed = line.text.trim();
    if (trimmed.isEmpty) {
      return [pw.SizedBox(height: 4)]; // Espacement pour les lignes vides
    }

    final command = _parseTemplateCommand(
      trimmed,
      line.number,
      lineText: line.text,
      blockLines: line.blockLines,
    );
    if (command != null) {
      return _buildCommandWidgets(command, styles, assets);
    }

    final mdElement = md.Document().parse(line.text).firstOrNull;
    if (mdElement is md.Element) {
      return [
        _formatMarkdown(
          mdElement,
          line.number,
          line.text,
          styles,
          assets,
        ),
      ];
    }

    return [
      pw.Text(
        _insertInformation(line.text, line.number, lineText: line.text),
        style: styles.classic,
      ),
    ];
  }).toList();
}

List<pw.Widget> _buildCommandWidgets(
  _TemplateCommand command,
  _PdfTemplateStyles styles,
  _PdfTemplateAssets assets,
) {
  // Les commandes ont déjà été validées par le parser. Cette étape ne décide
  // que du rendu et retourne un widget vide lorsque la donnée est absente.
  switch (command.type) {
    case _TemplateCommandType.cover:
      return [_buildContractCover(styles, assets)];
    case _TemplateCommandType.finalOffer:
      return [_buildFinalOfferPage(styles, assets)];
    case _TemplateCommandType.coverBrand:
      return [
        _buildEditableCoverBrand(
          command.arguments[0],
          command.arguments[1],
          command.lineNumber,
          command.sourceLine,
          styles,
          assets,
        ),
      ];
    case _TemplateCommandType.coverTitle:
      return [
        _buildEditableCoverTitle(
          command.arguments[0],
          command.arguments[1],
          command.lineNumber,
          command.sourceLine,
          styles,
        ),
      ];
    case _TemplateCommandType.doubleBoxes:
      return [
        _buildEditableDoubleBoxes(
          command.arguments,
          command.lineNumber,
          command.sourceLine,
          styles,
        ),
      ];
    case _TemplateCommandType.offerComparison:
      return [
        _buildEditableOfferComparisonTable(
          _parseOfferTable(command.blockLines, command.lineNumber),
          command.lineNumber,
          command.sourceLine,
          styles,
        ),
      ];
    case _TemplateCommandType.offerPricing:
      return [
        _buildOfferPricingTable(
          styles,
          monthlyLabel: command.arguments[0],
          annualLabel: command.arguments[1],
          lineNumber: command.lineNumber,
          lineText: command.sourceLine,
        ),
      ];
    case _TemplateCommandType.offerNote:
      return [
        _buildInlineTemplateText(
          command.arguments.first,
          command.lineNumber,
          styles.small.copyWith(fontSize: 5.15, lineSpacing: .5),
          styles.bold.copyWith(fontSize: 5.15, lineSpacing: .5),
        ),
      ];
    case _TemplateCommandType.offerTerms:
      return [
        _buildInlineTemplateText(
          command.arguments.first,
          command.lineNumber,
          styles.small.copyWith(fontSize: 6.3),
          styles.bold.copyWith(fontSize: 6.3),
        ),
      ];
    case _TemplateCommandType.annexText:
      final widgets = _buildAnnexTextWidgets(styles, assets);
      return widgets.isEmpty ? [pw.Container()] : widgets;
    case _TemplateCommandType.imageList:
      if (imageList.isEmpty) {
        return [pw.Container()];
      }

      final widgets = <pw.Widget>[];
      final text = imageList.length > 1 ? 'PIÈCES JOINTES' : 'PIÈCE JOINTE';
      widgets.add(_buildTitleBanner(text, styles, assets));

      for (int i = 0; i < imageList.length; i += _attachmentsPerRow) {
        widgets.add(
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 8),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
              children: [
                pw.ClipRRect(
                  horizontalRadius: 5,
                  verticalRadius: 5,
                  child: pw.SizedBox(
                    width: _attachmentImageWidth,
                    height: _attachmentImageHeight,
                    child: pw.Image(
                      pw.MemoryImage(base64Decode(imageList[i])),
                      fit: pw.BoxFit.cover,
                    ),
                  ),
                ),
                if (i + 1 < imageList.length)
                  pw.ClipRRect(
                    horizontalRadius: 5,
                    verticalRadius: 5,
                    child: pw.SizedBox(
                      width: _attachmentImageWidth,
                      height: _attachmentImageHeight,
                      child: pw.Image(
                        pw.MemoryImage(base64Decode(imageList[i + 1])),
                        fit: pw.BoxFit.cover,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      }

      return widgets;
    case _TemplateCommandType.astreinteText:
      final astreinteTexte = variablesContrat['hasAstreinte']
          ? _insertInformation(
              command.arguments[0],
              command.lineNumber,
              lineText: command.sourceLine,
            )
          : _insertInformation(
              command.arguments[1],
              command.lineNumber,
              lineText: command.sourceLine,
            );
      return [
        _buildBulletRow(astreinteTexte, styles.classic),
      ];
    case _TemplateCommandType.astreintePrice:
      if (!variablesContrat['hasAstreinte']) {
        return [pw.Container()];
      }

      return [
        pw.Padding(
          padding: const pw.EdgeInsets.only(left: 20),
          child: pw.Row(
            children: [
              pw.Text(
                _insertInformation(
                  command.arguments.first,
                  command.lineNumber,
                  lineText: command.sourceLine,
                ),
                style: styles.bold,
              ),
              pw.Spacer(),
              variablesContrat['montantAstreinte'] == 0.0
                  ? pw.Text('Offerte', style: styles.bold)
                  : pw.Text(
                      '${(variablesContrat['montantAstreinte'] as double).toInt()} €',
                      style: styles.bold,
                    ),
            ],
          ),
        ),
      ];
    case _TemplateCommandType.complementPricing:
      return _buildComplementPricingWidgets(styles);
    case _TemplateCommandType.calendar:
      if (selectedCalendar.isEmpty) {
        return [pw.Container()];
      }
      return buildCalendar(selectedCalendar, styles.classic, styles.bold);
    case _TemplateCommandType.operation:
      if ((variablesContrat['equipPicked'] as List<dynamic>).isEmpty) {
        return [pw.Container()];
      }
      return buildOperation(
        variablesContrat['equipPicked'] as List<Equipment>,
        styles.classic,
        styles.bold,
      );
    case _TemplateCommandType.equipment:
      if ((variablesContrat['equipPicked'] as List<dynamic>).isEmpty) {
        return [pw.Container()];
      }
      return buildEquipment(
        variablesContrat['equipPicked'] as List<Equipment>,
        styles.classic,
        styles.bold,
      );
    case _TemplateCommandType.twoColumns:
      return [
        _buildTwoColumns(
          command.arguments
              .map(
                (argument) => _insertInformation(
                  argument,
                  command.lineNumber,
                  lineText: command.sourceLine,
                ),
              )
              .toList(),
          styles.bold,
        ),
      ];
    case _TemplateCommandType.boxes:
      return [
        _buildBoxes(
          command.arguments
              .map(
                (argument) => _insertInformation(
                  argument,
                  command.lineNumber,
                  lineText: command.sourceLine,
                ),
              )
              .toList(),
          styles,
          assets,
        ),
      ];
    case _TemplateCommandType.separator:
      return [
        pw.Divider(
          color: _picquetteBorderGrey,
          thickness: .7,
        ),
      ];
    case _TemplateCommandType.pageBreak:
      return const [];
  }
}

pw.Widget _formatMarkdown(
  dynamic mdContent,
  int lineNumber,
  String lineText,
  _PdfTemplateStyles styles,
  _PdfTemplateAssets assets,
) {
  final mdText = _insertInformation(
    mdContent.textContent,
    lineNumber,
    lineText: lineText,
  );

  if (mdContent is md.Element) {
    final children = mdContent.children ?? const <md.Node>[];
    final child = children.isNotEmpty ? children.first : null;

    if (mdContent.tag == 'h1') {
      return _buildTitleBanner(mdText, styles, assets);
    }

    if (mdContent.tag == 'h2') {
      return pw.Padding(
        padding: const pw.EdgeInsets.only(top: 8, bottom: 10),
        child: pw.Center(
          child: pw.Text(
            mdText.toUpperCase(),
            textAlign: pw.TextAlign.center,
            style: styles.pageTitle,
          ),
        ),
      );
    }

    if (mdContent.tag == 'hr') {
      return pw.Divider(
        color: _picquetteBorderGrey,
        thickness: .7,
      );
    }

    final rawTrimmed = lineText.trim();
    final wholeLineBold = RegExp(r'^\*\*.+\*\*$').hasMatch(rawTrimmed);
    if (child is md.Element && child.tag == 'strong' && wholeLineBold) {
      final highlightedMatch = RegExp(r'<s>(.*?)</s>').firstMatch(mdText);
      if (highlightedMatch != null) {
        return pw.Text(highlightedMatch.group(1)!, style: styles.underline);
      }
      return pw.Padding(
        padding: const pw.EdgeInsets.only(top: 5, bottom: 1),
        child: pw.Text(mdText, style: styles.subheading),
      );
    }

    if (mdContent.tag == 'ul') {
      return _buildBulletRow(mdText, styles.classic);
    }

    if (mdContent.tag == 'em') {
      return pw.Text(mdText, style: styles.italic);
    }

    if (mdContent.tag == 'p') {
      final underlinedMatch = RegExp(r'<u>(.*?)</u>').firstMatch(mdText);
      if (underlinedMatch != null) {
        return pw.Text(underlinedMatch.group(1)!, style: styles.underline);
      }
      if (lineText.contains('**') ||
          RegExp(r'<br\s*/?>', caseSensitive: false).hasMatch(lineText)) {
        return _buildInlineTemplateText(
          lineText,
          lineNumber,
          styles.classic,
          styles.bold,
        );
      }
      return pw.Text(mdText, style: styles.classic);
    }
  }

  return pw.Container();
}

pw.Widget _buildInlineTemplateText(
  String source,
  int lineNumber,
  pw.TextStyle normalStyle,
  pw.TextStyle boldStyle,
) {
  final normalized = source.replaceAll(
    RegExp(r'<br\s*/?>', caseSensitive: false),
    '\n',
  );
  final spans = <pw.InlineSpan>[];
  var cursor = 0;
  for (final match
      in RegExp(r'\*\*(.+?)\*\*', dotAll: true).allMatches(normalized)) {
    if (match.start > cursor) {
      spans.add(
        pw.TextSpan(
          text: _insertInformation(
            normalized.substring(cursor, match.start),
            lineNumber,
            lineText: source,
          ),
        ),
      );
    }
    spans.add(
      pw.TextSpan(
        text: _insertInformation(
          match.group(1)!,
          lineNumber,
          lineText: source,
        ),
        style: boldStyle,
      ),
    );
    cursor = match.end;
  }
  if (cursor < normalized.length) {
    spans.add(
      pw.TextSpan(
        text: _insertInformation(
          normalized.substring(cursor),
          lineNumber,
          lineText: source,
        ),
      ),
    );
  }
  return pw.RichText(
    text: pw.TextSpan(style: normalStyle, children: spans),
  );
}

pw.Widget _buildContractCover(
  _PdfTemplateStyles styles,
  _PdfTemplateAssets assets,
) {
  final contractNumber = variablesContrat['numeroContrat']?.toString() ?? '';
  final clientName = variablesContrat['entreprise']?.toString() ?? '';
  final clientAddress = <String>[
    variablesContrat['adresse1']?.toString() ?? '',
    variablesContrat['adresse2']?.toString() ?? '',
  ].where((line) => line.trim().isNotEmpty).join('\n');
  final contractorAddress = formatContractorAddressForContract(
    variablesContrat['adressePrestataire']?.toString() ?? '',
  );

  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    children: [
      pw.SizedBox(height: 92),
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Image(
            assets.logoImage,
            width: 145,
            height: 70,
            fit: pw.BoxFit.contain,
          ),
          pw.SizedBox(width: 10),
          pw.Expanded(
            child: _buildHeavyText(
              'FROID &\nCLIMATISATION',
              styles.title.copyWith(fontSize: 13),
            ),
          ),
          _buildHeavyText(
            'CONTRAT PRO',
            styles.title.copyWith(fontSize: 19),
          ),
        ],
      ),
      pw.SizedBox(height: 24),
      _buildHeavyText(
        'CONTRAT DE MAINTENANCE',
        styles.pageTitle.copyWith(fontSize: 16),
        textAlign: pw.TextAlign.center,
      ),
      pw.SizedBox(height: 2),
      pw.Text(
        'N°SAV$contractNumber',
        textAlign: pw.TextAlign.center,
        style: styles.bold.copyWith(fontSize: 11),
      ),
      pw.SizedBox(height: 18),
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: _buildPartyCard(
              eyebrow: 'Entre',
              title: 'Ets PICQUETTE',
              address: contractorAddress,
              caption: 'ci-après désigné : Ets PICQUETTE',
              styles: styles,
            ),
          ),
          pw.SizedBox(width: _twoColumnGap),
          pw.Expanded(
            child: _buildPartyCard(
              eyebrow: 'et',
              title: clientName,
              address: clientAddress,
              caption: 'ci-après désigné : le client\nConcernant',
              styles: styles,
            ),
          ),
        ],
      ),
      pw.SizedBox(height: 22),
    ],
  );
}

pw.Widget _buildEditableCoverBrand(
  String leftText,
  String rightText,
  int lineNumber,
  String lineText,
  _PdfTemplateStyles styles,
  _PdfTemplateAssets assets,
) {
  return pw.Column(
    children: [
      pw.SizedBox(height: 92),
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Image(
            assets.logoImage,
            width: 145,
            height: 70,
            fit: pw.BoxFit.contain,
          ),
          pw.SizedBox(width: 10),
          pw.Expanded(
            child: _buildHeavyText(
              _plainTemplateText(leftText, lineNumber, lineText),
              styles.title.copyWith(fontSize: 13),
            ),
          ),
          _buildHeavyText(
            _plainTemplateText(rightText, lineNumber, lineText),
            styles.title.copyWith(fontSize: 19),
          ),
        ],
      ),
      pw.SizedBox(height: 24),
    ],
  );
}

pw.Widget _buildEditableCoverTitle(
  String title,
  String subtitle,
  int lineNumber,
  String lineText,
  _PdfTemplateStyles styles,
) {
  return pw.Column(
    children: [
      _buildHeavyText(
        _plainTemplateText(title, lineNumber, lineText),
        styles.pageTitle.copyWith(fontSize: 16),
        textAlign: pw.TextAlign.center,
      ),
      pw.SizedBox(height: 2),
      pw.Text(
        _plainTemplateText(subtitle, lineNumber, lineText),
        textAlign: pw.TextAlign.center,
        style: styles.bold.copyWith(fontSize: 11),
      ),
      pw.SizedBox(height: 18),
    ],
  );
}

pw.Widget _buildEditableDoubleBoxes(
  List<String> texts,
  int lineNumber,
  String lineText,
  _PdfTemplateStyles styles,
) {
  // Le même composant sert à la couverture et aux signatures. Sa hauteur
  // dépend uniquement du nombre de lignes afin de conserver une page aérée.
  final lineCounts = texts.map(_simpleFormattedLineCount).toList();
  final height = lineCounts.reduce(math.max) <= 2 ? 82.0 : 105.0;

  return pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      for (int index = 0; index < texts.length; index++) ...[
        if (index > 0) pw.SizedBox(width: _twoColumnGap),
        pw.Expanded(
          child: pw.Container(
            height: height,
            padding: const pw.EdgeInsets.fromLTRB(12, 9, 12, 6),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: _picquetteBorderGrey, width: .8),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
              color: PdfColors.white,
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: _buildSimpleFormattedLines(
                texts[index],
                lineNumber,
                lineText,
                normalStyle: styles.small.copyWith(fontSize: 7.2),
                boldStyle: styles.bold.copyWith(fontSize: 9.2),
              ),
            ),
          ),
        ),
      ],
    ],
  );
}

String _plainTemplateText(String text, int lineNumber, String lineText) {
  return _insertInformation(text, lineNumber, lineText: lineText)
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll('**', '');
}

int _simpleFormattedLineCount(String text) {
  return text.split(RegExp(r'<br\s*/?>', caseSensitive: false)).length;
}

List<pw.Widget> _buildSimpleFormattedLines(
  String source,
  int lineNumber,
  String lineText, {
  required pw.TextStyle normalStyle,
  required pw.TextStyle boldStyle,
  pw.TextAlign textAlign = pw.TextAlign.left,
}) {
  final rawLines = source.split(
    RegExp(r'<br\s*/?>', caseSensitive: false),
  );
  return rawLines.map((rawLine) {
    final trimmed = rawLine.trim();
    final isBold = trimmed.startsWith('**') && trimmed.endsWith('**');
    final content = isBold && trimmed.length >= 4
        ? trimmed.substring(2, trimmed.length - 2)
        : trimmed.replaceAll('**', '');
    return pw.Text(
      _insertInformation(content, lineNumber, lineText: lineText),
      textAlign: textAlign,
      style: isBold ? boldStyle : normalStyle,
    );
  }).toList(growable: false);
}

pw.Widget _buildPartyCard({
  required String eyebrow,
  required String title,
  required String address,
  required String caption,
  required _PdfTemplateStyles styles,
}) {
  return pw.Container(
    height: 105,
    padding: const pw.EdgeInsets.fromLTRB(18, 13, 14, 10),
    decoration: pw.BoxDecoration(
      color: PdfColors.white,
      border: pw.Border.all(color: _picquetteBorderGrey, width: .8),
      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(eyebrow, style: styles.small.copyWith(fontSize: 7.5)),
        pw.SizedBox(height: 2),
        pw.Text(title, style: styles.bold.copyWith(fontSize: 9.2)),
        if (address.trim().isNotEmpty) ...[
          pw.SizedBox(height: 1),
          pw.Text(address, style: styles.bold.copyWith(fontSize: 8.2)),
        ],
        pw.Spacer(),
        pw.Text(caption, style: styles.small.copyWith(fontSize: 7.2)),
      ],
    ),
  );
}

List<pw.Widget> _buildAnnexTextWidgets(
  _PdfTemplateStyles styles,
  _PdfTemplateAssets assets,
) {
  final annex = contractAnnex;
  final subtitles = annex.displayableSubtitles;
  if (subtitles.isEmpty) {
    return const <pw.Widget>[];
  }

  final widgets = <pw.Widget>[
    _buildTitleBanner(
      annex.title.trim().isNotEmpty ? annex.title.trim() : 'Annexe',
      styles,
      assets,
    ),
  ];

  for (final subtitle in subtitles) {
    final subtitleTitle = subtitle.title.trim();
    if (subtitleTitle.isNotEmpty) {
      widgets.add(
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: 12, bottom: 4),
          child: pw.Text(subtitleTitle, style: styles.bold),
        ),
      );
    }

    for (final remark in subtitle.displayableRemarks) {
      widgets.add(
        _buildBulletRow(
          remark.text.trim(),
          styles.classic,
        ),
      );
    }
  }

  return widgets;
}

List<pw.Widget> _buildComplementPricingWidgets(_PdfTemplateStyles styles) {
  // Le renderer affiche les montants fournis par l'état métier ; il ne recalcule
  // ni les coefficients d'option ni la TVA afin d'éviter une seconde formule.
  final widgets = <pw.Widget>[
    _buildPriceRow(
      'Prix main d\'oeuvre HT',
      '${formatEuroAmount(montantHT)} €',
      styles.bold,
      styles.bold,
    ),
  ];

  if (variablesContrat['hasAstreinte'] == true) {
    widgets.add(
      _buildPriceRow(
        'Astreinte HT',
        montantAstreinte == 0
            ? 'Offerte'
            : '${formatEuroAmount(montantAstreinte)} €',
        styles.classic,
        styles.bold,
      ),
    );
  }

  for (final service in contractComplement.displayableServices) {
    final label =
        service.name.trim().isNotEmpty ? service.name.trim() : 'Prestation';
    widgets.add(
      _buildPriceRow(
        label,
        '${formatEuroAmount(service.priceHt)} €',
        styles.classic,
        styles.classic,
      ),
    );
  }

  widgets.add(
    pw.Divider(
      color: PdfColors.black,
      thickness: 1.0,
    ),
  );
  widgets.add(
    _buildPriceRow(
      'Total de base HT',
      '${formatEuroAmount(complementBaseTotalHt)} €',
      styles.bold,
      styles.bold,
    ),
  );
  widgets.add(
    _buildPriceRow(
      'Total de base TTC (TVA: ${formatEuroAmount(customTva)}%)',
      '${formatEuroAmount(calculateOptionTheoreticalSingleTtc(1))} €',
      styles.bold,
      styles.bold,
    ),
  );
  widgets.add(pw.SizedBox(height: 12));
  widgets.add(_buildComplementOptionsRow(styles));

  return widgets;
}

pw.Widget _buildFinalOfferPage(
  _PdfTemplateStyles styles,
  _PdfTemplateAssets assets,
) {
  // Le texte de repli appartient uniquement au document : il ne modifie pas la
  // durée persistée si aucune durée n'a été choisie dans l'interface.
  final selectedDuration =
      variablesContrat['dureeContrat']?.toString().trim() ?? '';
  final displayedDuration = selectedDuration.isEmpty
      ? '1 an renouvelable par tacite reconduction'
      : selectedDuration;

  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    children: [
      _buildTitleBanner(
        'TABLEAU COMPARATIF DE NOS OFFRES',
        styles,
        assets,
        topPadding: 0,
      ),
      pw.SizedBox(height: 6),
      _buildOfferComparisonTable(styles),
      pw.SizedBox(height: 4),
      pw.Text(
        '* Les délais d’intervention garantis s’appliquent aux demandes qualifiées d’urgentes par nos services, notamment en cas d’arrêt total d’installation,\n'
        '  de risque pour la sécurité des personnes ou des biens, ou de situation susceptible d’entrainer une interruption significative de l’activité du client.',
        style: styles.small.copyWith(fontSize: 5.15, lineSpacing: .5),
      ),
      pw.SizedBox(height: 13),
      _buildTitleBanner('TARIFS ET SIGNATURES', styles, assets),
      pw.SizedBox(height: 6),
      _buildOfferPricingTable(styles),
      pw.SizedBox(height: 9),
      pw.RichText(
        text: pw.TextSpan(
          style: styles.small.copyWith(fontSize: 6.3),
          children: [
            pw.TextSpan(
              text: 'Durée du contrat : ',
              style: styles.bold.copyWith(fontSize: 6.3),
            ),
            pw.TextSpan(
              text: '$displayedDuration. ',
            ),
            pw.TextSpan(
              text: 'Périodicité : ',
              style: styles.bold.copyWith(fontSize: 6.3),
            ),
            const pw.TextSpan(
              text: 'Suivre le « Calendrier prévisionnel des visites ». ',
            ),
          ],
        ),
      ),
      pw.SizedBox(height: 21),
      pw.Row(
        children: [
          pw.Expanded(
            child: _buildFinalSignatureBox('Ets PICQUETTE', styles),
          ),
          pw.SizedBox(width: _twoColumnGap),
          pw.Expanded(child: _buildFinalSignatureBox('CLIENT', styles)),
        ],
      ),
    ],
  );
}

pw.Widget _buildEditableOfferComparisonTable(
  _OfferTableData data,
  int lineNumber,
  String lineText,
  _PdfTemplateStyles styles,
) {
  const defaultRowHeights = <double>[59, 55, 48, 53, 44, 43, 62];
  return pw.Table(
    columnWidths: const {
      0: pw.FixedColumnWidth(_offerTableFirstColumnWidth),
      1: pw.FlexColumnWidth(),
      2: pw.FlexColumnWidth(),
      3: pw.FlexColumnWidth(),
    },
    border: const pw.TableBorder(
      horizontalInside: pw.BorderSide(color: PdfColors.white, width: .8),
      verticalInside: pw.BorderSide(color: PdfColors.white, width: .8),
    ),
    children: [
      pw.TableRow(
        children: [
          _buildOfferHeaderCell(
            height: 37,
            child: _buildHeavyText(
              _plainTemplateText(data.headers[0], lineNumber, lineText),
              styles.bold.copyWith(color: PdfColors.white, fontSize: 8.2),
              textAlign: pw.TextAlign.center,
            ),
          ),
          for (int index = 1; index < data.headers.length; index++)
            _buildOfferHeaderCell(
              height: 37,
              child: _buildEditableComparisonPackageHeader(
                index,
                data.headers[index],
                lineNumber,
                lineText,
                styles,
              ),
            ),
        ],
      ),
      for (int rowIndex = 0; rowIndex < data.rows.length; rowIndex++)
        _buildComparisonRow(
          height: _editableOfferRowHeight(
            data.rows[rowIndex],
            rowIndex < defaultRowHeights.length
                ? defaultRowHeights[rowIndex]
                : 44,
          ),
          styles: styles,
          label: _buildCenteredLines(
            _buildSimpleFormattedLines(
              _stripOfferMarker(data.rows[rowIndex][0]),
              lineNumber,
              lineText,
              normalStyle: styles.classic.copyWith(
                fontSize: 7.05,
                lineSpacing: .35,
              ),
              boldStyle: styles.bold.copyWith(
                fontSize: 7.05,
                lineSpacing: .35,
              ),
              textAlign: pw.TextAlign.center,
            ),
          ),
          offers: [
            for (int columnIndex = 1; columnIndex < 4; columnIndex++)
              _buildOfferFeature(
                styles,
                checked: _offerMarkerValue(data.rows[rowIndex][columnIndex]),
                lines: _buildSimpleFormattedLines(
                  _stripOfferMarker(data.rows[rowIndex][columnIndex]),
                  lineNumber,
                  lineText,
                  normalStyle: styles.classic.copyWith(
                    fontSize: 7.05,
                    lineSpacing: .35,
                  ),
                  boldStyle: styles.bold.copyWith(
                    fontSize: 7.05,
                    lineSpacing: .35,
                  ),
                  textAlign: pw.TextAlign.center,
                ).where((widget) => widget is! pw.SizedBox).toList(),
              ),
          ],
        ),
    ],
  );
}

pw.Widget _buildEditableComparisonPackageHeader(
  int optionIndex,
  String text,
  int lineNumber,
  String lineText,
  _PdfTemplateStyles styles,
) {
  return pw.Column(
    mainAxisAlignment: pw.MainAxisAlignment.center,
    children: [
      _buildStars(optionIndex, size: 9.5),
      pw.SizedBox(height: 1),
      _buildHeavyText(
        _plainTemplateText(text, lineNumber, lineText).toUpperCase(),
        styles.bold.copyWith(
          color: PdfColors.white,
          fontSize: 7.4,
          letterSpacing: -.25,
        ),
        textAlign: pw.TextAlign.center,
      ),
    ],
  );
}

double _editableOfferRowHeight(List<String> cells, double defaultHeight) {
  var maximumLines = 1;
  var hasMarker = false;
  for (final cell in cells) {
    maximumLines = math.max(
      maximumLines,
      _simpleFormattedLineCount(_stripOfferMarker(cell)),
    );
    hasMarker = hasMarker || _offerMarkerValue(cell) != null;
  }
  final requiredHeight = 20 + maximumLines * 7.2 + (hasMarker ? 10 : 0);
  return math.max(defaultHeight, requiredHeight);
}

bool? _offerMarkerValue(String source) {
  final trimmed = source.trimLeft().toLowerCase();
  if (trimmed.startsWith(':inclus:') || trimmed.startsWith('✓')) return true;
  if (trimmed.startsWith(':non_inclus:') || trimmed.startsWith('•')) {
    return false;
  }
  return null;
}

String _stripOfferMarker(String source) {
  return source
      .replaceFirst(
        RegExp(
          r'^\s*(?::inclus:|:non_inclus:|:vide:|✓|•)\s*',
          caseSensitive: false,
        ),
        '',
      )
      .trim();
}

pw.Widget _buildOfferComparisonTable(_PdfTemplateStyles styles) {
  // Les trois offres correspondent aux trois options du modèle de complément.
  // Toute évolution de leur nombre doit donc faire évoluer le domaine et les
  // deux tableaux de cette page ensemble.
  return pw.Table(
    columnWidths: const {
      0: pw.FixedColumnWidth(_offerTableFirstColumnWidth),
      1: pw.FlexColumnWidth(),
      2: pw.FlexColumnWidth(),
      3: pw.FlexColumnWidth(),
    },
    border: const pw.TableBorder(
      horizontalInside: pw.BorderSide(color: PdfColors.white, width: .8),
      verticalInside: pw.BorderSide(color: PdfColors.white, width: .8),
    ),
    children: [
      pw.TableRow(
        children: [
          _buildOfferHeaderCell(
            height: 37,
            child: _buildHeavyText(
              'PRESTATIONS',
              styles.bold.copyWith(color: PdfColors.white, fontSize: 8.2),
            ),
          ),
          for (int index = 1; index <= _contractOptionCount; index++)
            _buildOfferHeaderCell(
              height: 37,
              child: _buildComparisonPackageHeader(index, styles),
            ),
        ],
      ),
      _buildComparisonRow(
        height: 59,
        styles: styles,
        label: _buildCenteredLines([
          _offerLine('Accès astreinte', styles, bold: true),
          _offerLine('(24h/24 & 7j/7)', styles, bold: true),
        ]),
        offers: [
          _buildOfferFeature(
            styles,
            checked: true,
            lines: [
              _offerLine('Taux horaire classique', styles),
              _offerLine('majoré de 100% + frais de', styles, bold: true),
              _offerLine('déplacement', styles),
            ],
          ),
          for (int i = 0; i < 2; i++)
            _buildOfferFeature(
              styles,
              checked: true,
              lines: [
                _offerLine('Tarif préférentiel :', styles, bold: true),
                _offerLine('taux horaire classique +', styles),
                _offerLine('frais de déplacement', styles),
              ],
            ),
        ],
      ),
      _buildComparisonRow(
        height: 55,
        styles: styles,
        label: _buildCenteredLines([
          _offerLine('Délai d’intervention', styles, bold: true),
          _offerLine('(hors astreinte)', styles, bold: true),
          _offerLine('Du lundi au vendredi', styles),
          _offerLine('de 7h30 à 17h30', styles),
        ]),
        offers: [
          _buildOfferFeature(
            styles,
            checked: true,
            lines: [
              _offerLine('Aucune garantie', styles),
              _offerLine('contractuelle de délai', styles),
            ],
          ),
          _buildOfferFeature(
            styles,
            checked: true,
            lines: [
              _offerLine('Garantie sous', styles, bold: true),
              _offerLine('48 heures*', styles, bold: true),
            ],
          ),
          _buildOfferFeature(
            styles,
            checked: true,
            lines: [
              _offerLine('Garantie sous', styles, bold: true),
              _offerLine('24 heures*', styles, bold: true),
            ],
          ),
        ],
      ),
      _buildComparisonRow(
        height: 48,
        styles: styles,
        label: _buildCenteredLines([
          _offerLine('Portail client :', styles, bold: true),
          _offerLine('suivi, factures et', styles),
          _offerLine('rapports d’intervention', styles),
        ]),
        offers: [
          _buildOfferFeature(styles, checked: false),
          for (int i = 0; i < 2; i++)
            _buildOfferFeature(
              styles,
              checked: true,
              lines: [
                _offerLine('Accès complet', styles, bold: true),
                _offerLine('portail client', styles, bold: true),
              ],
            ),
        ],
      ),
      _buildComparisonRow(
        height: 53,
        styles: styles,
        label: _buildCenteredLines([
          _offerLine('Priorisation des', styles, bold: true),
          _offerLine('demandes générales', styles, bold: true),
          _offerLine('(Devis, documents,', styles),
          _offerLine('infos...)', styles),
        ]),
        offers: [
          _buildOfferFeature(styles, checked: false),
          for (int i = 0; i < 2; i++)
            _buildOfferFeature(
              styles,
              checked: true,
              lines: [_offerLine('Prioritaire', styles, bold: true)],
            ),
        ],
      ),
      _buildComparisonRow(
        height: 44,
        styles: styles,
        label: _buildCenteredLines([
          _offerLine('Technicien', styles, bold: true),
          _offerLine('référent dédié', styles, bold: true),
        ]),
        offers: [
          _buildOfferFeature(styles, checked: false),
          _buildOfferFeature(styles, checked: false),
          _buildOfferFeature(
            styles,
            lines: [
              _offerLine('Amélioration du suivi', styles, bold: true),
              _offerLine('des installations', styles),
              _offerLine('(assistance et technique)', styles),
            ],
          ),
        ],
      ),
      _buildComparisonRow(
        height: 43,
        styles: styles,
        label: _buildCenteredLines([
          _offerLine('Réunion annuelle', styles, bold: true),
          _offerLine('de suivi en', styles),
          _offerLine('visioconférence', styles),
        ]),
        offers: [
          _buildOfferFeature(styles, checked: false),
          _buildOfferFeature(styles, checked: false),
          _buildOfferFeature(styles, checked: true),
        ],
      ),
      _buildComparisonRow(
        height: 62,
        styles: styles,
        label: _buildCenteredLines([
          _offerLine('Pièces', styles, bold: true),
          _offerLine('détachées SAV', styles, bold: true),
        ]),
        offers: [
          _buildOfferFeature(styles, checked: false),
          _buildOfferFeature(styles, checked: false),
          _buildOfferFeature(
            styles,
            checked: true,
            lines: [
              _offerLine('- 10 % sur la fourniture des', styles),
              _offerLine('pièces détachées SAV', styles),
              _offerLine('(hors fluides frigorigènes).', styles),
            ],
          ),
        ],
      ),
    ],
  );
}

pw.TableRow _buildComparisonRow({
  required double height,
  required _PdfTemplateStyles styles,
  required pw.Widget label,
  required List<pw.Widget> offers,
}) {
  return pw.TableRow(
    children: [
      _buildOfferBodyCell(
        height: height,
        color: _picquetteMediumBlue,
        child: label,
      ),
      ...offers.map(
        (offer) => _buildOfferBodyCell(
          height: height,
          color: _picquetteLightBlue,
          child: offer,
        ),
      ),
    ],
  );
}

pw.Widget _buildOfferHeaderCell({
  required double height,
  required pw.Widget child,
}) {
  return pw.Container(
    height: height,
    alignment: pw.Alignment.center,
    padding: const pw.EdgeInsets.symmetric(horizontal: 3, vertical: 3),
    color: _picquettePurple,
    child: child,
  );
}

pw.Widget _buildOfferBodyCell({
  required double height,
  required PdfColor color,
  required pw.Widget child,
}) {
  return pw.Container(
    height: height,
    alignment: pw.Alignment.center,
    padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 3),
    color: color,
    child: child,
  );
}

pw.Widget _buildComparisonPackageHeader(
  int optionIndex,
  _PdfTemplateStyles styles,
) {
  return pw.Column(
    mainAxisAlignment: pw.MainAxisAlignment.center,
    children: [
      _buildStars(optionIndex, size: 9.5),
      pw.SizedBox(height: 1),
      _buildHeavyText(
        _comparisonPackageName(optionIndex),
        styles.bold.copyWith(
          color: PdfColors.white,
          fontSize: 7.4,
          letterSpacing: -.25,
        ),
        textAlign: pw.TextAlign.center,
      ),
    ],
  );
}

String _comparisonPackageName(int optionIndex) {
  final title = getContractComplementOption(optionIndex).title.trim();
  final displayTitle = title.isEmpty ? 'OPTION $optionIndex' : title;
  if (displayTitle.toLowerCase().startsWith('picquette ')) {
    return displayTitle.toUpperCase();
  }
  return 'PICQUETTE ${displayTitle.toUpperCase()}';
}

pw.Widget _buildOfferFeature(
  _PdfTemplateStyles styles, {
  bool? checked,
  List<pw.Widget> lines = const [],
}) {
  return pw.Column(
    mainAxisAlignment: pw.MainAxisAlignment.center,
    children: [
      if (checked == true) _buildCheckMark(),
      if (checked == false) _buildUnavailableDot(),
      if (checked != null && lines.isNotEmpty) pw.SizedBox(height: 1),
      ...lines,
    ],
  );
}

pw.Widget _buildCenteredLines(List<pw.Widget> lines) {
  return pw.Column(
    mainAxisAlignment: pw.MainAxisAlignment.center,
    children: lines,
  );
}

pw.Widget _offerLine(
  String text,
  _PdfTemplateStyles styles, {
  bool bold = false,
}) {
  return pw.Text(
    text,
    textAlign: pw.TextAlign.center,
    style: (bold ? styles.bold : styles.classic).copyWith(
      fontSize: 7.05,
      lineSpacing: .35,
    ),
  );
}

pw.Widget _buildCheckMark() {
  return pw.CustomPaint(
    size: const PdfPoint(16, 12),
    painter: (canvas, size) {
      canvas
        ..setStrokeColor(_picquettePurple)
        ..setLineWidth(2.4)
        ..moveTo(1, 6.5)
        ..lineTo(5.5, 2)
        ..lineTo(15, 11)
        ..strokePath();
    },
  );
}

pw.Widget _buildUnavailableDot() {
  return pw.Container(
    width: 2.2,
    height: 2.2,
    decoration: const pw.BoxDecoration(
      color: PdfColors.black,
      shape: pw.BoxShape.circle,
    ),
  );
}

pw.Widget _buildStars(int count, {required double size}) {
  return pw.Row(
    mainAxisSize: pw.MainAxisSize.min,
    children: [
      for (int index = 0; index < count; index++) ...[
        pw.SizedBox(
          width: size,
          height: size,
          child: pw.Polygon(
            fillColor: _picquetteCyan,
            points: <PdfPoint>[
              PdfPoint(size * .50, 0),
              PdfPoint(size * .61, size * .36),
              PdfPoint(size, size * .38),
              PdfPoint(size * .69, size * .60),
              PdfPoint(size * .80, size),
              PdfPoint(size * .50, size * .76),
              PdfPoint(size * .20, size),
              PdfPoint(size * .31, size * .60),
              PdfPoint(0, size * .38),
              PdfPoint(size * .39, size * .36),
            ],
          ),
        ),
        if (index + 1 < count) pw.SizedBox(width: 1.3),
      ],
    ],
  );
}

pw.Widget _buildOfferPricingTable(
  _PdfTemplateStyles styles, {
  String monthlyLabel =
      '**Paiement Mensuel**<br>12 mensualités<br>Facturation mensuelle',
  String annualLabel =
      '**Paiement Annuel**<br>Paiement comptant à la<br>signature du contrat',
  int lineNumber = 0,
  String lineText = '',
}) {
  return pw.Table(
    columnWidths: const {
      0: pw.FixedColumnWidth(_offerTableFirstColumnWidth),
      1: pw.FlexColumnWidth(),
      2: pw.FlexColumnWidth(),
      3: pw.FlexColumnWidth(),
    },
    border: const pw.TableBorder(
      horizontalInside: pw.BorderSide(color: PdfColors.white, width: .8),
      verticalInside: pw.BorderSide(color: PdfColors.white, width: .8),
    ),
    children: [
      pw.TableRow(
        children: [
          pw.SizedBox(height: 22),
          for (int index = 1; index <= _contractOptionCount; index++)
            _buildPricingHeader(index, styles),
        ],
      ),
      pw.TableRow(
        children: [
          _buildPricingLabel(
            monthlyLabel,
            lineNumber,
            lineText,
            styles,
          ),
          for (int index = 1; index <= _contractOptionCount; index++)
            _buildPricingChoice(index, monthly: true, styles: styles),
        ],
      ),
      pw.TableRow(
        children: [
          _buildPricingLabel(
            annualLabel,
            lineNumber,
            lineText,
            styles,
          ),
          for (int index = 1; index <= _contractOptionCount; index++)
            _buildPricingChoice(index, monthly: false, styles: styles),
        ],
      ),
    ],
  );
}

pw.Widget _buildPricingHeader(int optionIndex, _PdfTemplateStyles styles) {
  final title = getContractComplementOption(optionIndex).title.trim();
  return pw.Container(
    height: 22,
    color: _picquettePurple,
    alignment: pw.Alignment.center,
    padding: const pw.EdgeInsets.symmetric(horizontal: 3),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.center,
      children: [
        _buildStars(optionIndex, size: 7),
        pw.SizedBox(width: 4),
        _buildHeavyText(
          (title.isEmpty ? 'OPTION $optionIndex' : title).toUpperCase(),
          styles.bold.copyWith(
            color: PdfColors.white,
            fontSize: 7.3,
            letterSpacing: -.2,
          ),
        ),
      ],
    ),
  );
}

pw.Widget _buildPricingLabel(
  String text,
  int lineNumber,
  String lineText,
  _PdfTemplateStyles styles,
) {
  return pw.Container(
    height: 39,
    color: _picquetteMediumBlue,
    alignment: pw.Alignment.center,
    child: pw.Column(
      mainAxisAlignment: pw.MainAxisAlignment.center,
      children: _buildSimpleFormattedLines(
        text,
        lineNumber,
        lineText,
        normalStyle: styles.small.copyWith(fontSize: 5.4, lineSpacing: .25),
        boldStyle: styles.bold.copyWith(fontSize: 7.25),
        textAlign: pw.TextAlign.center,
      ),
    ),
  );
}

pw.Widget _buildPricingChoice(
  int optionIndex, {
  required bool monthly,
  required _PdfTemplateStyles styles,
}) {
  final monthlyHt = _priceTtcToHt(
    calculateDisplayedOptionMonthlyTtc(optionIndex),
  );
  final annualHt = _priceTtcToHt(
    calculateDisplayedOptionSingleTtc(optionIndex),
  );
  final primaryPrice = monthly ? monthlyHt : annualHt;
  final secondaryPrice = monthly ? monthlyHt * 12 : annualHt / 12;
  final primaryUnit = monthly ? '€ HT / mois' : '€ HT / an';
  final secondaryUnit = monthly ? '€ HT / an' : '€ HT / mois';

  return pw.Container(
    height: 39,
    color: _picquetteLightBlue,
    padding: const pw.EdgeInsets.symmetric(horizontal: 8),
    child: pw.Row(
      children: [
        pw.Container(
          width: 17,
          height: 17,
          decoration: pw.BoxDecoration(
            color: PdfColors.white,
            border: pw.Border.all(color: PdfColors.grey700, width: .7),
          ),
        ),
        pw.SizedBox(width: 6),
        pw.Expanded(
          child: pw.Column(
            mainAxisAlignment: pw.MainAxisAlignment.center,
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                '${formatEuroAmount(primaryPrice)} $primaryUnit',
                textAlign: pw.TextAlign.right,
                style: styles.bold.copyWith(fontSize: 7.15),
              ),
              pw.Text(
                'soit ${formatEuroAmount(secondaryPrice)} $secondaryUnit',
                textAlign: pw.TextAlign.right,
                style: styles.italic.copyWith(fontSize: 5.6),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

double _priceTtcToHt(double priceTtc) {
  // Les montants métier sont TTC ; le tableau final les présente hors taxes.
  // Aucun arrondi intermédiaire n'est appliqué pour conserver le calcul source.
  final tvaFactor = 1 + customTva / 100;
  return tvaFactor == 0 ? priceTtc : priceTtc / tvaFactor;
}

pw.Widget _buildFinalSignatureBox(
  String party,
  _PdfTemplateStyles styles,
) {
  return pw.Container(
    height: 82,
    padding: const pw.EdgeInsets.fromLTRB(10, 8, 10, 6),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: _picquetteBorderGrey, width: .8),
      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Signature', style: styles.classic.copyWith(fontSize: 8)),
        pw.Text(party, style: styles.bold.copyWith(fontSize: 8.4)),
      ],
    ),
  );
}

pw.Widget _buildHeavyText(
  String text,
  pw.TextStyle style, {
  pw.TextAlign textAlign = pw.TextAlign.left,
}) {
  return pw.CustomPaint(
    painter: (canvas, size) {
      canvas
        ..setStrokeColor(style.color ?? PdfColors.black)
        ..setLineWidth(.28);
    },
    child: pw.Text(
      text,
      textAlign: textAlign,
      style: style.copyWith(
        renderingMode: PdfTextRenderingMode.fillAndStroke,
      ),
    ),
  );
}

pw.Widget _buildTitleBanner(
  String text,
  _PdfTemplateStyles styles,
  _PdfTemplateAssets assets, {
  double topPadding = 6,
}) {
  return pw.Padding(
    padding: pw.EdgeInsets.only(top: topPadding, bottom: 5),
    child: pw.Container(
      width: double.infinity,
      height: 26,
      alignment: pw.Alignment.center,
      color: _picquetteSectionGrey,
      child: _buildHeavyText(
        text.toUpperCase(),
        styles.title,
        textAlign: pw.TextAlign.center,
      ),
    ),
  );
}

pw.Widget _buildPriceRow(
  String label,
  String value,
  pw.TextStyle labelStyle,
  pw.TextStyle valueStyle,
) {
  return pw.Padding(
    padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 2.5),
    child: pw.Row(
      children: [
        pw.Expanded(
          child: pw.Text(label, style: labelStyle),
        ),
        pw.SizedBox(width: 12),
        pw.Text(value, style: valueStyle),
      ],
    ),
  );
}

pw.Widget _buildComplementOptionsRow(_PdfTemplateStyles styles) {
  return pw.Table(
    columnWidths: const {
      0: pw.FixedColumnWidth(_complementOptionsFirstColumnWidth),
      1: pw.FlexColumnWidth(),
      2: pw.FlexColumnWidth(),
      3: pw.FlexColumnWidth(),
    },
    border: const pw.TableBorder(
      horizontalInside: pw.BorderSide(color: PdfColors.white, width: .7),
      verticalInside: pw.BorderSide(color: PdfColors.white, width: .7),
    ),
    children: [
      pw.TableRow(
        children: [
          pw.Container(height: 25),
          ..._contractOptionIndexes.map(
            (index) => _buildOptionHeaderCell(
              getContractComplementOption(index).title,
              styles,
            ),
          ),
        ],
      ),
      pw.TableRow(
        children: [
          _buildPaymentLabelCell(
            'PAIEMENT MENSUEL',
            '12 mensualités',
            styles,
          ),
          ..._contractOptionIndexes.map(
            (index) => _buildPriceChoiceCell(
              '${formatEuroAmount(calculateDisplayedOptionMonthlyTtc(index))} € TTC / mois',
              styles,
            ),
          ),
        ],
      ),
      pw.TableRow(
        children: [
          _buildPaymentLabelCell(
            'PAIEMENT ANNUEL',
            'Paiement comptant à la signature',
            styles,
          ),
          ..._contractOptionIndexes.map(
            (index) => _buildPriceChoiceCell(
              '${formatEuroAmount(calculateDisplayedOptionSingleTtc(index))} € TTC / an',
              styles,
            ),
          ),
        ],
      ),
    ],
  );
}

pw.Widget _buildOptionHeaderCell(
  String title,
  _PdfTemplateStyles styles,
) {
  return pw.Container(
    height: 25,
    alignment: pw.Alignment.center,
    color: _picquettePurple,
    padding: const pw.EdgeInsets.symmetric(horizontal: 4),
    child: pw.Text(
      '*  ${title.toUpperCase()}',
      textAlign: pw.TextAlign.center,
      style: styles.bold.copyWith(color: PdfColors.white, fontSize: 7.3),
    ),
  );
}

pw.Widget _buildPaymentLabelCell(
  String title,
  String subtitle,
  _PdfTemplateStyles styles,
) {
  return pw.Container(
    height: 51,
    color: _picquetteMediumBlue,
    alignment: pw.Alignment.center,
    padding: const pw.EdgeInsets.symmetric(horizontal: 5),
    child: pw.Column(
      mainAxisAlignment: pw.MainAxisAlignment.center,
      children: [
        pw.Text(
          title,
          textAlign: pw.TextAlign.center,
          style: styles.bold.copyWith(fontSize: 7.6),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          subtitle,
          textAlign: pw.TextAlign.center,
          style: styles.small.copyWith(fontSize: 5.8),
        ),
      ],
    ),
  );
}

pw.Widget _buildPriceChoiceCell(String price, _PdfTemplateStyles styles) {
  return pw.Container(
    height: 51,
    color: _picquetteLightBlue,
    padding: const pw.EdgeInsets.symmetric(horizontal: 8),
    child: pw.Row(
      children: [
        pw.Container(
          width: 14,
          height: 14,
          decoration: pw.BoxDecoration(
            color: PdfColors.white,
            border: pw.Border.all(color: PdfColors.black, width: .7),
          ),
        ),
        pw.SizedBox(width: 6),
        pw.Expanded(
          child: pw.Text(
            price,
            style: styles.bold.copyWith(fontSize: 7.2),
          ),
        ),
      ],
    ),
  );
}

pw.Widget _buildBulletRow(
  String text,
  pw.TextStyle classicStyle,
) {
  return pw.Padding(
    padding: const pw.EdgeInsets.only(left: 8, bottom: 2),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: 3.5),
          child: pw.Container(
            width: 5,
            height: 5,
            color: _picquetteCyan,
          ),
        ),
        pw.SizedBox(width: 6),
        pw.Expanded(child: pw.Text(text, style: classicStyle)),
      ],
    ),
  );
}

pw.Widget _buildTwoColumns(List<String> parts, pw.TextStyle boldStyle) {
  final cleanedParts = parts.map((part) => part.trim()).toList();
  return pw.Padding(
    padding: const pw.EdgeInsets.only(left: 20),
    child: cleanedParts.length > 1
        ? pw.Row(
            children: [
              pw.Text(cleanedParts.first, style: boldStyle),
              pw.Spacer(),
              pw.Text(cleanedParts.sublist(1).join(' | '), style: boldStyle),
            ],
          )
        : pw.Text(
            cleanedParts.isNotEmpty ? cleanedParts.first : '',
            style: boldStyle,
          ),
  );
}

pw.Widget _buildBoxes(
  List<String> phrases,
  _PdfTemplateStyles styles,
  _PdfTemplateAssets assets,
) {
  // La commande historique alterne ses arguments entre les deux colonnes.
  // Conserver cette répartition évite de changer les templates existants.
  final box1 = <String>[];
  final box2 = <String>[];

  for (int i = 0; i < phrases.length; i++) {
    if (i.isEven) {
      box1.add(phrases[i]);
    } else {
      box2.add(phrases[i]);
    }
  }

  return pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Expanded(child: _buildBox(box1, styles)),
      pw.SizedBox(width: _twoColumnGap),
      pw.Expanded(
        child: _buildBox(
          box2,
          styles,
          signatureImage: assets.signatureImage,
        ),
      ),
    ],
  );
}

pw.Widget _buildBox(
  List<String> phrases,
  _PdfTemplateStyles styles, {
  pw.MemoryImage? signatureImage,
}) {
  return pw.Container(
    height: 94,
    padding: const pw.EdgeInsets.fromLTRB(12, 9, 12, 6),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: _picquetteBorderGrey, width: .8),
      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
      color: PdfColors.white,
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Signature', style: styles.classic.copyWith(fontSize: 8)),
        if (phrases.isNotEmpty)
          pw.Text(phrases.first, style: styles.bold.copyWith(fontSize: 9.2)),
        if (phrases.length > 1)
          pw.Text(
            phrases.skip(1).where((text) => text.trim().isNotEmpty).join('\n'),
            style: styles.small,
          ),
        if (signatureImage != null)
          pw.Expanded(
            child: pw.Align(
              alignment: pw.Alignment.bottomCenter,
              child: pw.Image(
                signatureImage,
                width: 100,
                height: 40,
                fit: pw.BoxFit.contain,
              ),
            ),
          ),
      ],
    ),
  );
}
