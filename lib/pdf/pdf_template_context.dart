part of '../create_pdf.dart';

class _PdfTemplateAssets {
  const _PdfTemplateAssets({
    required this.footerImage,
    required this.heroImage,
    required this.logoImage,
    required this.signatureImage,
    required this.classicFont,
    required this.boldFont,
    required this.italicFont,
  });

  final pw.MemoryImage footerImage;
  final pw.MemoryImage heroImage;
  final pw.MemoryImage logoImage;
  final pw.MemoryImage signatureImage;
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
    required this.pageTitle,
    required this.subheading,
    required this.small,
  });

  final pw.TextStyle classic;
  final pw.TextStyle bold;
  final pw.TextStyle italic;
  final pw.TextStyle underline;
  final pw.TextStyle highlighted;
  final pw.TextStyle title;
  final pw.TextStyle pageTitle;
  final pw.TextStyle subheading;
  final pw.TextStyle small;
}

const _picquettePurple = PdfColors.blue900;
const _picquetteCyan = PdfColors.blue500;
const _picquetteLightBlue = PdfColors.blue50;
const _picquetteMediumBlue = PdfColors.blue100;
const _picquetteSectionGrey = PdfColors.grey200;
const _picquetteBorderGrey = PdfColors.grey300;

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
  final footerBytes = await rootBundle.load('assets/contract_footer.png');
  final heroBytes = await rootBundle.load('assets/contract_hero.jpg');
  final logoBytes = await rootBundle.load('assets/logo.png');
  final signatureBytes = await rootBundle.load('assets/signature.png');
  final classicFontBytes =
      await rootBundle.load('assets/fonts/Gotham-Book.ttf');
  final boldFontBytes = await rootBundle.load('assets/fonts/Gotham-Bold.ttf');
  final italicFontBytes =
      await rootBundle.load('assets/fonts/Gotham-BookItalic.ttf');

  return _PdfTemplateAssets(
    footerImage: pw.MemoryImage(footerBytes.buffer.asUint8List()),
    heroImage: pw.MemoryImage(heroBytes.buffer.asUint8List()),
    logoImage: pw.MemoryImage(logoBytes.buffer.asUint8List()),
    signatureImage: pw.MemoryImage(signatureBytes.buffer.asUint8List()),
    classicFont: pw.Font.ttf(classicFontBytes),
    boldFont: pw.Font.ttf(boldFontBytes),
    italicFont: pw.Font.ttf(italicFontBytes),
  );
}

_PdfTemplateStyles _buildPdfTemplateStyles(_PdfTemplateAssets assets) {
  return _PdfTemplateStyles(
    classic: pw.TextStyle(
      font: assets.classicFont,
      fontSize: 8.8,
      lineSpacing: 1.8,
      color: PdfColors.black,
    ),
    bold: pw.TextStyle(
      font: assets.boldFont,
      fontSize: 8.8,
      lineSpacing: 1.2,
      color: PdfColors.black,
    ),
    italic: pw.TextStyle(
      font: assets.italicFont,
      fontSize: 8.2,
      lineSpacing: 1.2,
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
      fontSize: 15,
      fontWeight: pw.FontWeight.bold,
      letterSpacing: -.45,
      color: _picquettePurple,
    ),
    pageTitle: pw.TextStyle(
      font: assets.boldFont,
      fontSize: 15,
      fontWeight: pw.FontWeight.bold,
      letterSpacing: -.45,
      color: _picquettePurple,
    ),
    subheading: pw.TextStyle(
      font: assets.boldFont,
      fontSize: 9,
      fontWeight: pw.FontWeight.bold,
      letterSpacing: -.15,
      color: _picquettePurple,
    ),
    small: pw.TextStyle(
      font: assets.classicFont,
      fontSize: 7,
      lineSpacing: 1,
    ),
  );
}

_PdfTemplatePageThemes _buildPdfTemplatePageThemes(_PdfTemplateAssets assets) {
  final pageFormat = PdfPageFormat.a4;
  const horizontalMargin = 36.0;
  const footerSpacing = 8.0;
  final contentMargin = pw.EdgeInsets.only(
    bottom: footerSpacing,
    top: 36,
    left: horizontalMargin,
    right: horizontalMargin,
  );

  // Apparence d'une page classique (sans image dans l'en-tête)
  final mainPageTheme = pw.PageTheme(
    pageFormat: pageFormat,
    margin: contentMargin,
  );

  // Apparence de la première page (avec image dans l'en-tête)
  final firstPageTheme = pw.PageTheme(
    pageFormat: pageFormat,
    margin: contentMargin,
    buildBackground: (context) {
      return pw.FullPage(
        ignoreMargins: true,
        child: pw.Stack(
          children: [
            if (context.pageNumber == 1) ...[
              pw.Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: pw.SizedBox(
                  width: pageFormat.width,
                  height: 102,
                  child: pw.Image(
                    assets.heroImage,
                    fit: pw.BoxFit.cover,
                  ),
                ),
              ),
              pw.Positioned(
                top: 102,
                left: 0,
                right: 0,
                child: pw.Container(height: 10, color: _picquetteCyan),
              ),
              pw.Positioned(
                top: 102,
                left: 0,
                child: pw.Container(
                  width: pageFormat.width * .34,
                  height: 10,
                  color: _picquettePurple,
                ),
              ),
            ],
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
  removeLegacyOnCallData();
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

    if (key == 'dureeContrat' && value.toString().trim().isEmpty) {
      // Le repli ne modifie pas l'état sauvegardé : il évite seulement une
      // phrase incomplète lorsque l'ancien contrat n'avait pas encore de durée.
      return '1 an renouvelable par tacite reconduction';
    }

    if (value is double) {
      if (const <String>{
        'montantHT',
        'totalHT',
        'montantTTC',
      }.contains(key)) {
        return formatEuroAmount(value);
      }
      return formatDecimalNumber(value);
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
