import 'package:contrapp/object/equipment.dart';
import 'package:contrapp/object/operation.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';

const _operationHeaderColor = PdfColors.blue900;
const _operationLightBlue = PdfColors.blue50;
const _operationMediumBlue = PdfColors.blue100;

List<pw.Widget> buildOperation(
  List<Equipment> equipments,
  pw.TextStyle style,
  pw.TextStyle styleBold,
) {
  return equipments.map((equipment) {
    if (equipment.operationsNotifier.value.isEmpty) return pw.Container();
    return pw.Table(
      columnWidths: {
        0: const pw.FixedColumnWidth(447),
        1: const pw.FixedColumnWidth(76),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: _operationHeaderColor),
          children: [
            pw.Container(
              alignment: pw.Alignment.center,
              padding: const pw.EdgeInsets.all(4),
              height: 22,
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
              height: 22,
              child: pw.Text(
                'PAR AN',
                textAlign: pw.TextAlign.center,
                style: styleBold.copyWith(
                  color: PdfColors.white,
                  fontSize: 7.5,
                ),
              ),
            ),
          ],
        ),
        ...buildTableRows(equipment.operationsNotifier.value, style),
      ],
      border: const pw.TableBorder(
        horizontalInside: pw.BorderSide(color: PdfColors.white, width: 0.7),
        verticalInside: pw.BorderSide(color: PdfColors.white, width: 0.7),
      ),
    );
  }).toList();
}

List<pw.TableRow> buildTableRows(
    List<Operation> operations, pw.TextStyle style) {
  List<pw.TableRow> rows = [];

  for (var operation in operations) {
    // Calculer la hauteur maximale de la ligne
    double maxHeight = calculateMaxHeight(
        [(operation.operationNameNotifier.value), '${operation.visits}'],
        style);

    rows.add(
      pw.TableRow(
        children: [
          buildCell(
            operation.operationNameNotifier.value,
            style,
            maxHeight,
            _operationLightBlue,
          ),
          buildCell(
            '${operation.visits}',
            style,
            maxHeight,
            _operationMediumBlue,
          ),
        ],
      ),
    );
  }

  return rows;
}

double calculateMaxHeight(List<String> texts, pw.TextStyle style) {
  var maxHeight = 0.0;
  for (final text in texts) {
    final height = measureTextHeight(text, style);
    if (height > maxHeight) {
      maxHeight = height;
    }
  }
  return maxHeight;
}

double measureTextHeight(String text, pw.TextStyle style) {
  return 18.0 * ((text.length / 75).ceil().clamp(1, 4));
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
    padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 2),
    child: pw.Text(
      text,
      style: style.copyWith(fontSize: 8),
      textAlign: pw.TextAlign.center,
    ),
  );
}
