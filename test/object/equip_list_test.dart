import 'package:contrapp/object/equip_list.dart';
import 'package:contrapp/object/equipment.dart';
import 'package:contrapp/object/machine.dart';
import 'package:contrapp/object/operation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EquipList ordering and updates', () {
    late EquipList list;
    late Equipment equipment;

    setUp(() {
      list = EquipList();
      equipment = Equipment(
        equipName: 'Centrale',
        machines: [
          Machine(information: 'A'),
          Machine(information: 'B'),
          Machine(information: 'C'),
        ],
        operations: [
          Operation(operationName: 'Op A', visits: 1),
          Operation(operationName: 'Op B', visits: 2),
          Operation(operationName: 'Op C', visits: 3),
        ],
      );
      list.addEquipment(equipment);
    });

    test('equipment moves change order and do nothing at boundaries', () {
      final second = Equipment.oneValue(equipName: 'Vitrine');
      final third = Equipment.oneValue(equipName: 'Pompe');
      list.addEquipment(second);
      list.addEquipment(third);

      list.moveEquipmentUp(second);
      expect(list.equipList.map((item) => item.equipName), [
        'Vitrine',
        'Centrale',
        'Pompe',
      ]);

      list.moveEquipmentUp(second);
      list.moveEquipmentDown(third);
      expect(list.equipList.map((item) => item.equipName), [
        'Vitrine',
        'Centrale',
        'Pompe',
      ]);
    });

    test('machine moves change order and do nothing at boundaries', () {
      final middle = equipment.machines[1];

      list.moveMachineUp(equipment, middle);
      expect(
        equipment.machines.map((machine) => machine.information.value),
        ['B', 'A', 'C'],
      );

      list.moveMachineUp(equipment, middle);
      list.moveMachineDown(equipment, equipment.machines.last);
      expect(
        equipment.machines.map((machine) => machine.information.value),
        ['B', 'A', 'C'],
      );
    });

    test('operation moves change order and do nothing at boundaries', () {
      final middle = equipment.operationsNotifier.value[1];

      list.moveOperationDown(equipment.equipName, middle);
      expect(_operationNames(equipment), ['Op A', 'Op C', 'Op B']);

      list.moveOperationDown(equipment.equipName, middle);
      list.moveOperationUp(
          equipment.equipName, equipment.operationsNotifier.value.first);
      expect(_operationNames(equipment), ['Op A', 'Op C', 'Op B']);
    });

    test('applyVisitsPerYearToOperations updates every differing operation',
        () {
      final notificationCounts = <int>[];
      list.addListener(() => notificationCounts.add(1));

      final updated = list.applyVisitsPerYearToOperations('Centrale', 2);

      expect(updated, 2);
      expect(equipment.operationsNotifier.value.map((item) => item.visits), [
        2,
        2,
        2,
      ]);
      expect(notificationCounts, hasLength(1));
    });

    test('applyVisitsPerYearToOperations is a no-op when values already match',
        () {
      for (final operation in equipment.operationsNotifier.value) {
        operation.visits = 4;
      }
      var notifications = 0;
      list.addListener(() => notifications++);

      final updated = list.applyVisitsPerYearToOperations('Centrale', 4);

      expect(updated, 0);
      expect(notifications, 0);
    });

    test('changedDefaultSelected adopts source ordering before selection', () {
      final operations = equipment.operationsNotifier.value;

      list.changedDefaultSelected(
        equipment.equipName,
        operations.first,
        true,
        [operations.last, operations.first, operations[1]],
      );

      expect(_operationNames(equipment), ['Op C', 'Op A', 'Op B']);
      expect(equipment.operationsNotifier.value[1].defaultSelected, isTrue);
    });

    test('removing equipment by name removes every matching name', () {
      list.addEquipment(Equipment.oneValue(equipName: 'Centrale'));

      list.removeEquipmentName('Centrale');

      expect(list.equipList, isEmpty);
    });

    test('list setter replaces content and notifies once', () {
      final replacement = Equipment.oneValue(equipName: 'Remplacement');
      var notifications = 0;
      list.addListener(() => notifications++);

      list.equipList = [replacement];

      expect(list.equipList, [replacement]);
      expect(notifications, 1);
    });
  });
}

List<String> _operationNames(Equipment equipment) {
  return equipment.operationsNotifier.value
      .map((operation) => operation.operationNameNotifier.value)
      .toList();
}
