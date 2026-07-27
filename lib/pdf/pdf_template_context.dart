part of '../create_pdf.dart';

class _PdfTemplateAssets {
  const _PdfTemplateAssets({
    required this.titleCadre,
    required this.footerImage,
    required this.headerImage,
    required this.signatureImage,
    required this.bulletImage,
    required this.classicFont,
    required this.boldFont,
    required this.italicFont,
  });

  final pw.MemoryImage titleCadre;
  final pw.MemoryImage footerImage;
  final pw.MemoryImage headerImage;
  final pw.MemoryImage signatureImage;
  final pw.MemoryImage bulletImage;
  final pw.Font classicFont;
  final pw.Font boldFont;
  final pw.Font italicFont;
}

class _PdfTemplateStyles {
  const _PdfTemplateStyles({
    required this.classic,
    required this.bold,
    required this.italic,
    required this.underline,
    required this.highlighted,
    required this.title,
  });

  final pw.TextStyle classic;
  final pw.TextStyle bold;
  final pw.TextStyle italic;
  final pw.TextStyle underline;
  final pw.TextStyle highlighted;
  final pw.TextStyle title;
}

class _PdfTemplatePageThemes {
  const _PdfTemplatePageThemes({
    required this.mainPageTheme,
    required this.firstPageTheme,
  });

  final pw.PageTheme mainPageTheme;
  final pw.PageTheme firstPageTheme;
}

Future<_PdfTemplateAssets> _loadPdfTemplateAssets() async {
  // Chargement des assets utilisées dans le PDF
  final titleCadreBytes = await rootBundle.load('assets/titleCadre.png');
  final footerBytes = await rootBundle.load('assets/footer.png');
  final headerBytes = await rootBundle.load('assets/header.png');
  final signatureBytes = await rootBundle.load('assets/signature.png');
  final bulletBytes = await rootBundle.load('assets/bulletPoint.png');
  final classicFontBytes =
      await rootBundle.load('assets/fonts/Gotham-Book.ttf');
  final boldFontBytes = await rootBundle.load('assets/fonts/Gotham-Bold.ttf');
  final italicFontBytes =
      await rootBundle.load('assets/fonts/Gotham-BookItalic.ttf');

  return _PdfTemplateAssets(
    titleCadre: pw.MemoryImage(titleCadreBytes.buffer.asUint8List()),
    footerImage: pw.MemoryImage(footerBytes.buffer.asUint8List()),
    headerImage: pw.MemoryImage(headerBytes.buffer.asUint8List()),
    signatureImage: pw.MemoryImage(signatureBytes.buffer.asUint8List()),
    bulletImage: pw.MemoryImage(bulletBytes.buffer.asUint8List()),
    classicFont: pw.Font.ttf(classicFontBytes),
    boldFont: pw.Font.ttf(boldFontBytes),
    italicFont: pw.Font.ttf(italicFontBytes),
  );
}

_PdfTemplateStyles _buildPdfTemplateStyles(_PdfTemplateAssets assets) {
  return _PdfTemplateStyles(
    classic: pw.TextStyle(
      font: assets.classicFont,
      fontSize: 12,
      lineSpacing: 5,
    ),
    bold: pw.TextStyle(
      font: assets.boldFont,
      fontSize: 12,
      lineSpacing: 2,
    ),
    italic: pw.TextStyle(
      font: assets.italicFont,
      fontSize: 12,
      lineSpacing: 0.3,
    ),
    underline: pw.TextStyle(
      font: assets.italicFont,
      decoration: pw.TextDecoration.underline,
    ),
    highlighted: const pw.TextStyle(
      background: pw.BoxDecoration(color: PdfColors.yellow),
    ),
    title: pw.TextStyle(
      font: assets.boldFont,
      fontSize: 20,
      color: PdfColors.white,
    ),
  );
}

_PdfTemplatePageThemes _buildPdfTemplatePageThemes(_PdfTemplateAssets assets) {
  final pageFormat = PdfPageFormat.a4;
  const footerSpacing = 12.0;
  final footerHeight = assets.footerImage.height! /
      (assets.footerImage.width as num) *
      pageFormat.width;
  final contentMargin = pw.EdgeInsets.only(
    bottom: footerHeight + footerSpacing,
    top: 20,
    left: 20,
    right: 20,
  );

  final footer = pw.SizedBox(
    width: pageFormat.width,
    child: pw.FittedBox(
      fit: pw.BoxFit.scaleDown,
      child: pw.Image(assets.footerImage),
    ),
  );

  final header = pw.Container(
    alignment: pw.Alignment.topCenter,
    child: pw.Image(assets.headerImage),
  );

  // Apparence d'une page classique (sans image dans l'en-tête)
  final mainPageTheme = pw.PageTheme(
    pageFormat: pageFormat,
    margin: contentMargin,
    buildBackground: (context) {
      return pw.FullPage(
        ignoreMargins: true,
        child: pw.Container(
          alignment: pw.Alignment.bottomCenter,
          child: footer,
        ),
      );
    },
  );

  // Apparence de la première page (avec image dans l'en-tête)
  final firstPageTheme = pw.PageTheme(
    pageFormat: pageFormat,
    margin: contentMargin,
    buildBackground: (context) {
      final pageWidth = pageFormat.width;
      return pw.FullPage(
        ignoreMargins: true,
        child: pw.Stack(
          children: [
            pw.Positioned(
              top: 0,
              child: pw.SizedBox(
                width: pageWidth,
                child: pw.FittedBox(
                  fit: pw.BoxFit.scaleDown,
                  child: header,
                ),
              ),
            ),
            pw.Positioned(
              bottom: 0,
              child: footer,
            ),
          ],
        ),
      );
    },
  );

  return _PdfTemplatePageThemes(
    mainPageTheme: mainPageTheme,
    firstPageTheme: firstPageTheme,
  );
}

void _prepareContractDataForPdf() {
  syncContractCalendarWithSelectedEquipments();
  variablesContrat['numeroContrat'] = generateNumeroContrat();
  variablesContrat['equipPicked'] = equipPicked.equipList;
  ensureContractorAddressSelection();
  ensureContractDurationSelection();
  ensureContractSignerSelection();
  ensureContractAnnexStructure();
  ensureContractComplementStructure();
  recomputeContractPriceTotals();
}

String _insertInformation(
  String text,
  int lineNumber, {
  String? lineText,
}) {
  String replaceVariable(Match match, String rawToken) {
    final key = _resolveVariableKey(rawToken);
    if (key == null) {
      throw _unknownVariableException(rawToken, lineNumber, lineText ?? text);
    }

    if (key == 'adressePrestataireInline') {
      return formatContractorAddressInline(
        variablesContrat['adressePrestataire']?.toString() ?? '',
      );
    }

    if (!variablesContrat.containsKey(key)) {
      throw PdfTemplateException(
        'Template PDF : ligne $lineNumber - la variable "$key" n\'est pas disponible dans l\'application.',
        lineNumber: lineNumber,
        lineText: lineText ?? text,
        suggestions: const <String>[
          'La variable existe dans le modèle, mais l\'application n\'a pas de valeur disponible au moment de créer le PDF.',
          'Essayez de compléter les informations du contrat, puis relancez la génération.',
        ],
      );
    }

    final value = variablesContrat[key];
    if (key == 'adressePrestataire') {
      return formatContractorAddressForContract(value.toString());
    }

    if (value is double) {
      return value.toInt().toString();
    }

    return value.toString();
  }

  return text.replaceAllMapped(
    RegExp(r'\{\{\s*([^{}]+?)\s*\}\}'),
    (match) => replaceVariable(match, match.group(1)!),
  );
}

Future<void> _savePdfDocument(pw.Document pdf) async {
  final cgvFile = findRootCgvFile();
  if (cgvFile == null) {
    throw const PdfTemplateException(
      'Génération PDF : aucun fichier contenant "cgv" dans son nom n\'a été trouvé à la racine de l\'application.',
      suggestions: <String>[
        'Ajoutez à la racine de l\'application le fichier des conditions générales avec "cgv" dans son nom.',
        'Exemple de nom accepté : cgv.pdf',
      ],
    );
  }

  final directory = pdfOutputDirectory();
  if (!await directory.exists()) {
    await directory.create(recursive: true);
  }

  await pdfOutputFile().writeAsBytes(await pdf.save());
  final cgvFileName = cgvFile.uri.pathSegments.last;
  await cgvFile.copy('${directory.path}${Platform.pathSeparator}$cgvFileName');
}
