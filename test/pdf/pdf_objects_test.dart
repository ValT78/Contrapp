import 'package:contrapp/object/contract_calendar.dart';
import 'package:contrapp/object/equipment.dart';
import 'package:contrapp/object/machine.dart';
import 'package:contrapp/object/operation.dart';
import 'package:contrapp/pdf/calendar_object.dart';
import 'package:contrapp/pdf/equipment_object.dart' as equipment_pdf;
import 'package:contrapp/pdf/operation_object.dart' as operation_pdf;
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;

void main() {
  final style = pw.TextStyle();
  final boldStyle = pw.TextStyle(fontWeight: pw.FontWeight.bold);

  test('equipment renderer preserves equipment and machine row counts', () {
    final widgets = equipment_pdf.buildEquipment(
      [
        Equipment(
          equipName: 'Premier',
          machines: [Machine(), Machine()],
        ),
        Equipment(
          equipName: 'Deuxième',
          machines: [Machine()],
        ),
      ],
      style,
      boldStyle,
    );

    expect(widgets, hasLength(2));
    expect((widgets[0] as pw.Table).children, hasLength(3));
    expect((widgets[1] as pw.Table).children, hasLength(2));
  });

  test('equipment without machines creates no empty table', () {
    final widgets = equipment_pdf.buildEquipment(
      [Equipment(equipName: 'Vide')],
      style,
      boldStyle,
    );

    expect(widgets, isEmpty);
  });

  test(
      'operation renderer uses an empty container for equipment without operations',
      () {
    final widgets = operation_pdf.buildOperation(
      [
        Equipment(equipName: 'Sans opération', machines: [Machine()]),
        Equipment(
          equipName: 'Avec opération',
          machines: [Machine()],
          operations: [Operation(operationName: 'Entretien')],
        ),
      ],
      style,
      boldStyle,
    );

    expect(widgets.first, isA<pw.Container>());
    expect(widgets.last, isA<pw.Table>());
    expect((widgets.last as pw.Table).children, hasLength(2));
  });

  test('calendar renderer shows only detailed operations having dates', () {
    final selectedOperation = createEmptyMonthSelection()..['Jan'] = true;
    final calendar = <String, EquipmentCalendarData>{
      'Centrale': {
        'months': createEmptyMonthSelection()..['Fév'] = true,
        'operations': {
          'Visible': selectedOperation,
          'Masquée': createEmptyMonthSelection(),
        },
      },
    };

    final table = buildCalendar(calendar, style, boldStyle).single as pw.Table;

    expect(table.children, hasLength(3));
    expect(table.children.first.repeat, isTrue);
  });
}
