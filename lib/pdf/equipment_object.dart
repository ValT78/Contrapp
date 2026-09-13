import 'package:contrapp/object/equipment.dart';
import 'package:contrapp/object/machine.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';

const _equipmentHeaderColor = PdfColors.blue900;
const _equipmentLightBlue = PdfColors.blue50;
const _equipmentMediumBlue = PdfColors.blue100;

List<pw.Widget> buildEquipment(
  List<Equipment> equipments,
  pw.TextStyle style,
  pw.TextStyle styleBold,
) {
  const pageHeight = 700.0; // Hauteur approximative disponible sur une page A4
  const rowHeight = 22.0; // Hauteur moyenne d'une ligne
  final widgets = <pw.Widget>[];

  double actualHeight =
      60; // Hauteur actuelle de la page (il y a un titre au début)

  for (final equipment in equipments) {
    //On a un tableau avec une certaines longueurs totales
    final allRows = buildTableRows(equipment.machines, style);
    int j = 0; // Nombre de lignes de ce tableau

    while (j < allRows.$1.length) {
      //On vérifie si un header + une ligne peuvent tenir sur la page actuelle
      if (actualHeight + 3 * rowHeight > pageHeight) {
        //Si non, on reset pour apsser à la page suivante
        actualHeight = 0;
      }

      int k = 0;
      //Si oui, on ajoute le header + les lignes jusqu'à atteindre la bas de la page
      actualHeight += rowHeight; // On ajoute la hauteur du header
      while (actualHeight < pageHeight && j + k < allRows.$1.length) {
        actualHeight += allRows.$2[j + k];
        k++;
      }

      //Tant qu'on a pas fini le tableau, à chaque fois qu'on atteint le bas de la apge, on génère un nouveau wifget
      final pageRows = allRows.$1.sublist(
        j,
        (j + k).clamp(0, allRows.$1.length),
      );

      widgets.add(
        pw.Table(
          columnWidths: {
            0: const pw.FixedColumnWidth(82),
            1: const pw.FixedColumnWidth(365),
            2: const pw.FixedColumnWidth(76),
          },
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: _equipmentHeaderColor),
              children: [
                pw.Container(
                  alignment: pw.Alignment.center,
                  padding: const pw.EdgeInsets.all(4),
                  height: rowHeight,
                  child: pw.Text(
                    'NOMBRE',
                    textAlign: pw.TextAlign.center,
                    style: styleBold.copyWith(
                      color: PdfColors.white,
                      fontSize: 7.5,
                    ),
                  ),
                ),
                pw.Container(
                  alignment: pw.Alignment.center,
                  padding: const pw.EdgeInsets.all(4),
                  height: rowHeight,
                  child: pw.Text(
                    equipment.equipName.toUpperCase(),
                    textAlign: pw.TextAlign.center,
                    style: styleBold.copyWith(
                      color: PdfColors.white,
                      fontSize: 7.5,
                    ),
                  ),
                ),
                pw.Container(
                  alignment: pw.Alignment.center,
                  padding: const pw.EdgeInsets.all(4),
                  height: rowHeight,
                  child: pw.Text(
                    'VISITES PAR AN',
                    textAlign: pw.TextAlign.center,
                    style: styleBold.copyWith(
                      color: PdfColors.white,
                      fontSize: 7.2,
                    ),
                  ),
                ),
              ],
            ),
            ...pageRows,
          ],
          border: const pw.TableBorder(
            horizontalInside: pw.BorderSide(color: PdfColors.white, width: 0.7),
            verticalInside: pw.BorderSide(color: PdfColors.white, width: 0.7),
          ),
        ),
      );
      j += k;
    }
  }

  return widgets;
}

(List<pw.TableRow>, List<double>) buildTableRows(
  List<Machine> machines,
  pw.TextStyle style,
) {
  final rows = <pw.TableRow>[];
  final heights = <double>[];

  for (var machine in machines) {
    // Calculer la hauteur maximale de la ligne
    double maxHeight = calculateMaxHeight([
      '${machine.number}',
      (machine.information.value),
      '${machine.visitsPerYear}'
    ], style);
    heights.add(maxHeight);

    rows.add(
      pw.TableRow(
        children: [
          buildCell(
              '${machine.number}', style, maxHeight, _equipmentMediumBlue),
          buildCell(
            machine.information.value,
            style,
            maxHeight,
            _equipmentLightBlue,
          ),
          buildCell(
            '${machine.visitsPerYear}',
            style,
            maxHeight,
            _equipmentMediumBlue,
          ),
        ],
      ),
    );
  }

  return (rows, heights);
}

double calculateMaxHeight(List<String> texts, pw.TextStyle style) {
  var maxHeight = 0.0;
  for (final text in texts) {
    final height = measureTextLength(text, style);
    if (height > maxHeight) {
      maxHeight = height;
    }
  }
  return maxHeight;
}

double measureTextLength(String text, pw.TextStyle style) {
  return 18.0 * ((text.length / 62).ceil().clamp(1, 4));
}

pw.Widget buildCell(
  String text,
  pw.TextStyle style,
  double height,
  PdfColor? color,
) {
  return pw.Container(
    height: height,
    alignment: pw.Alignment.center,
    color: color,
    padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 2),
    child: pw.Text(
      text,
      style: style.copyWith(fontSize: 8),
      textAlign: pw.TextAlign.center,
    ),
  );
}
