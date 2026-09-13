import 'dart:math';

import 'package:contrapp/object/contract_calendar.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

const _calendarPurple = PdfColors.blue900;
const _calendarLightBlue = PdfColors.blue50;
const _calendarMediumBlue = PdfColors.blue100;

pw.Widget buildCheckmark() {
  return pw.SvgImage(
    svg: '''
<svg viewBox="0 0 18 18" xmlns="http://www.w3.org/2000/svg">
  <path d="M2 9.5 L7 14 L16 3" fill="none" stroke="#3f397b" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
    width: 15,
    height: 15,
  );
}

class _CalendarRowData {
  const _CalendarRowData({
    required this.label,
    required this.monthsSelection,
    required this.style,
    required this.backgroundColor,
    this.leftPadding = 4,
  });

  final String label;
  final MonthSelection monthsSelection;
  final pw.TextStyle style;
  final PdfColor backgroundColor;
  final double leftPadding;

  double get rowHeight =>
      max(12.0 * (label.length / 27).ceil(), 26.0).toDouble();
}

List<pw.Widget> buildCalendar(
  SelectedCalendarData selectedCalendar,
  pw.TextStyle style,
  pw.TextStyle styleBold,
) {
  final rows = <_CalendarRowData>[];

  for (final equip in selectedCalendar.keys) {
    final equipmentMonths = getEquipmentMonthSelection(selectedCalendar, equip);
    final detailedOperations = getOperationMonthSelections(
      selectedCalendar,
      equip,
    ).entries.where((entry) => hasAnySelectedMonth(entry.value));

    rows.add(
      _CalendarRowData(
        label: equip,
        monthsSelection: equipmentMonths,
        style: style.copyWith(fontSize: 7.2),
        backgroundColor: _calendarMediumBlue,
      ),
    );

    for (final operation in detailedOperations) {
      rows.add(
        _CalendarRowData(
          label: operation.key,
          monthsSelection: operation.value,
          style: style.copyWith(fontSize: 6.5),
          backgroundColor: _calendarLightBlue,
          leftPadding: 12,
        ),
      );
    }
  }

  return [
    _buildCalendarTable(
      rows: rows,
      styleBold: styleBold,
    ),
  ];
}

pw.Widget _buildCalendarTable({
  required List<_CalendarRowData> rows,
  required pw.TextStyle styleBold,
}) {
  return pw.Table(
    columnWidths: {
      0: const pw.FixedColumnWidth(117),
      for (int i = 1; i <= calendarMonths.length; i++)
        i: const pw.FixedColumnWidth(33.8),
    },
    children: [
      pw.TableRow(
        repeat: true,
        decoration: const pw.BoxDecoration(color: _calendarPurple),
        children: [
          pw.Padding(
            padding: const pw.EdgeInsets.all(4),
            child: pw.Text(
              'EQUIPEMENT',
              textAlign: pw.TextAlign.center,
              style: styleBold.copyWith(
                color: PdfColors.white,
                fontSize: 7,
              ),
            ),
          ),
          ...calendarMonths.map(
            (month) => pw.Padding(
              padding: const pw.EdgeInsets.all(4),
              child: pw.Text(
                month,
                textAlign: pw.TextAlign.center,
                style: styleBold.copyWith(
                  color: PdfColors.white,
                  fontSize: 7,
                ),
              ),
            ),
          ),
        ],
      ),
      ...rows.map(_buildCalendarRow),
    ],
    border: const pw.TableBorder(
      horizontalInside: pw.BorderSide(color: PdfColors.white, width: 0.7),
      verticalInside: pw.BorderSide(color: PdfColors.white, width: 0.7),
    ),
  );
}

pw.TableRow _buildCalendarRow(_CalendarRowData row) {
  return pw.TableRow(
    children: [
      pw.Container(
        color: row.backgroundColor,
        height: row.rowHeight,
        child: pw.Padding(
          padding: pw.EdgeInsets.fromLTRB(row.leftPadding, 4, 4, 4),
          child: pw.Align(
            alignment: pw.Alignment.centerLeft,
            child: pw.Text(
              row.label,
              maxLines: 4,
              overflow: pw.TextOverflow.clip,
              style: row.style,
            ),
          ),
        ),
      ),
      ...calendarMonths.map(
        (month) => pw.Container(
          alignment: pw.Alignment.center,
          height: row.rowHeight,
          color: row.backgroundColor == _calendarMediumBlue
              ? _calendarLightBlue
              : row.backgroundColor,
          child: pw.Center(
            child: row.monthsSelection[month] == true
                ? buildCheckmark()
                : pw.Container(),
          ),
        ),
      ),
    ],
  );
}
