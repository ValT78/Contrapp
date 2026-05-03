part of '../create_pdf.dart';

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

  // Première page : on prend les éléments de la première page du template
  pdf.addPage(
    pw.Page(
      pageTheme: pageThemes.firstPageTheme,
      build: (pw.Context context) {
        return pw.Column(
          mainAxisSize: pw.MainAxisSize.min,
          children: _markdownToWidget(markdownPages.first, styles, assets),
        );
      },
    ),
  );

  // Pages suivantes : on prend les éléments des pages suivantes sauf la dernière
  for (int i = 1; i < markdownPages.length - 1; i++) {
    pdf.addPage(
      pw.MultiPage(
        maxPages: 200,
        pageTheme: pageThemes.mainPageTheme,
        build: (pw.Context context) {
          return _markdownToWidget(markdownPages[i], styles, assets);
        },
      ),
    );
  }

  // Dernière page : on ajoute la signature
  pdf.addPage(
    pw.Page(
      pageTheme: pageThemes.mainPageTheme,
      build: (pw.Context context) {
        return pw.Stack(
          children: [
            pw.Column(
              mainAxisSize: pw.MainAxisSize.min,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: _markdownToWidget(markdownPages.last, styles, assets),
            ),
            pw.Positioned(
              bottom: 0,
              right: 0,
              child: pw.Image(assets.signatureImage, width: 300, height: 200),
            ),
          ],
        );
      },
    ),
  );
}

List<pw.Widget> _markdownToWidget(
  List<_TemplateLine> markdownLines,
  _PdfTemplateStyles styles,
  _PdfTemplateAssets assets,
) {
  return markdownLines.expand<pw.Widget>((line) {
    final trimmed = line.text.trim();
    if (trimmed.isEmpty) {
      return [pw.SizedBox(height: 8)]; // Espacement pour les lignes vides
    }

    final command = _parseTemplateCommand(
      trimmed,
      line.number,
      lineText: line.text,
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
  switch (command.type) {
    case _TemplateCommandType.annexText:
      final widgets = _buildAnnexTextWidgets(styles, assets);
      return widgets.isEmpty ? [pw.Container()] : widgets;
    case _TemplateCommandType.imageList:
      if (imageList.isEmpty) {
        return [pw.Container()];
      }

      final widgets = <pw.Widget>[];
      final text = imageList.length > 1 ? 'Pièces Jointes' : 'Pièce Jointe';
      widgets.add(_buildTitleBanner(text, styles, assets));

      for (int i = 0; i < imageList.length; i += 2) {
        widgets.add(
          pw.Padding(
            padding: const pw.EdgeInsets.all(10),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
              children: [
                pw.Container(
                  width: 240,
                  height: 330,
                  child: pw.Image(pw.MemoryImage(base64Decode(imageList[i]))),
                ),
                if (i + 1 < imageList.length)
                  pw.Container(
                    width: 240,
                    height: 330,
                    child: pw.Image(
                      pw.MemoryImage(base64Decode(imageList[i + 1])),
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
        pw.Padding(
          padding: const pw.EdgeInsets.only(left: 20),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Padding(
                padding: const pw.EdgeInsets.only(top: 3),
                child: pw.Image(assets.bulletImage, width: 10, height: 10),
              ),
              pw.SizedBox(width: 5),
              pw.Expanded(
                  child: pw.Text(astreinteTexte, style: styles.classic)),
            ],
          ),
        ),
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
        ),
      ];
    case _TemplateCommandType.separator:
      return [
        pw.Divider(
          color: PdfColors.black,
          thickness: 1.0,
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

    if (mdContent.tag == 'hr') {
      return pw.Divider(
        color: PdfColors.black,
        thickness: 1.0,
      );
    }

    if (child is md.Element && child.tag == 'strong') {
      final highlightedMatch = RegExp(r'<s>(.*?)</s>').firstMatch(mdText);
      if (highlightedMatch != null) {
        return pw.Text(highlightedMatch.group(1)!, style: styles.underline);
      }
      return pw.Text(mdText, style: styles.bold);
    }

    if (mdContent.tag == 'ul') {
      return _buildBulletRow(mdText, styles.classic, assets.bulletImage);
    }

    if (mdContent.tag == 'em') {
      return pw.Text(mdText, style: styles.italic);
    }

    if (mdContent.tag == 'p') {
      final underlinedMatch = RegExp(r'<u>(.*?)</u>').firstMatch(mdText);
      if (underlinedMatch != null) {
        return pw.Text(underlinedMatch.group(1)!, style: styles.underline);
      }
      return pw.Text(mdText, style: styles.classic);
    }
  }

  return pw.Container();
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
          assets.bulletImage,
        ),
      );
    }
  }

  return widgets;
}

List<pw.Widget> _buildComplementPricingWidgets(_PdfTemplateStyles styles) {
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

pw.Widget _buildTitleBanner(
  String text,
  _PdfTemplateStyles styles,
  _PdfTemplateAssets assets,
) {
  return pw.SizedBox(
    width: double.infinity,
    height: assets.titleCadre.height! /
        (assets.titleCadre.width as num) *
        (PdfPageFormat.a4.width -
            PdfPageFormat.a4.marginLeft -
            PdfPageFormat.a4.marginRight),
    child: pw.Stack(
      children: [
        pw.Image(assets.titleCadre, fit: pw.BoxFit.cover),
        pw.Center(
          child: pw.Text(text, style: styles.title),
        ),
      ],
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
    padding: const pw.EdgeInsets.only(left: 20, bottom: 4),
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
  return pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Expanded(child: _buildComplementOptionBox(1, styles)),
      pw.SizedBox(width: 10),
      pw.Expanded(child: _buildComplementOptionBox(2, styles)),
      pw.SizedBox(width: 10),
      pw.Expanded(child: _buildComplementOptionBox(3, styles)),
    ],
  );
}

pw.Widget _buildComplementOptionBox(
  int optionIndex,
  _PdfTemplateStyles styles,
) {
  final option = getContractComplementOption(optionIndex);

  return pw.Container(
    padding: const pw.EdgeInsets.all(10),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: PdfColors.blueGrey800),
      color: PdfColors.blue50,
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Center(
          child: pw.Text(option.title, style: styles.bold),
        ),
        pw.SizedBox(height: 10),
        pw.Text('Paiement comptant', style: styles.classic),
        pw.SizedBox(height: 3),
        pw.Text(
          '${formatEuroAmount(calculateDisplayedOptionSingleTtc(optionIndex))} €',
          style: styles.bold,
        ),
        pw.SizedBox(height: 10),
        pw.Text('12 mensualités', style: styles.classic),
        pw.SizedBox(height: 3),
        pw.Text(
          '${formatEuroAmount(calculateDisplayedOptionMonthlyTtc(optionIndex))} € / mois',
          style: styles.bold,
        ),
      ],
    ),
  );
}

pw.Widget _buildBulletRow(
  String text,
  pw.TextStyle classicStyle,
  pw.MemoryImage bulletImage,
) {
  return pw.Padding(
    padding: const pw.EdgeInsets.only(left: 20),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: 3),
          child: pw.Image(bulletImage, width: 10, height: 10),
        ),
        pw.SizedBox(width: 5),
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

pw.Widget _buildBoxes(List<String> phrases) {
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
    mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
    children: [
      _buildBox(box1),
      pw.Spacer(),
      _buildBox(box2),
    ],
  );
}

pw.Widget _buildBox(List<String> phrases) {
  return pw.Container(
    width: 200,
    height: 80,
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: PdfColors.black),
      color: PdfColors.white,
    ),
    child: pw.Column(
      mainAxisAlignment: pw.MainAxisAlignment.center,
      children: phrases.map((phrase) => pw.Text(phrase)).toList(),
    ),
  );
}
