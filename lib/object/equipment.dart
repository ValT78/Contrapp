import 'package:contrapp/object/machine.dart';
import 'package:contrapp/object/operation.dart';
import 'package:flutter/foundation.dart' show ValueNotifier;

String _normalizeEquipmentName(String rawName) {
  return rawName.replaceAll('\r', '').trim();
}

class Equipment extends Object {
  final String equipName;

  ValueNotifier<List<Operation>> operationsNotifier;

  List<Machine> machines;

  Equipment({
    required String equipName,
    List<Operation> operations = const [],
    this.machines = const [],
  })  : equipName = _normalizeEquipmentName(equipName),
        operationsNotifier = ValueNotifier<List<Operation>>(operations);

  // Constructeur nommé pour initialiser avec une machine par défaut
  Equipment.oneValue({
    required String equipName,
  })  : equipName = _normalizeEquipmentName(equipName),
        machines = [Machine()],
        operationsNotifier = ValueNotifier<List<Operation>>([]);

  Map<String, dynamic> toJson() {
    return {
      'equipName': equipName,
      'operations': operationsNotifier.value
          .map((operation) => operation.toJson())
          .toList(),
      'machines': machines.map((machine) => machine.toJson()).toList(),
    };
  }

  factory Equipment.fromJson(Map<String, dynamic> json) {
    final rawOperations = json['operations'];
    final rawMachines = json['machines'];

    return Equipment(
      equipName: json['equipName']?.toString() ?? '',
      operations: rawOperations is List
          ? rawOperations
              .whereType<Map>()
              .map(
                (operation) =>
                    Operation.fromJson(Map<String, dynamic>.from(operation)),
              )
              .toList()
          : <Operation>[],
      machines: rawMachines is List
          ? rawMachines
              .whereType<Map>()
              .map(
                (machine) =>
                    Machine.fromJson(Map<String, dynamic>.from(machine)),
              )
              .toList()
          : <Machine>[],
    );
  }

  Equipment clone() {
    return Equipment(
      equipName: equipName,
      operations: operationsNotifier.value
          .where((element) => element.defaultSelected)
          .map((operation) => operation.clone())
          .toList(),
      machines: machines.map((machine) => machine.clone()).toList(),
    );
  }

  Equipment copyWithName(String newEquipName) {
    return Equipment(
      equipName: newEquipName,
      operations: operationsNotifier.value
          .map((operation) => operation.clone())
          .toList(),
      machines: machines.map((machine) => machine.clone()).toList(),
    );
  }

  void addMachine(Machine machine) {
    machines.add(machine);
  }

  void addOperation(Operation operation) {
    operationsNotifier.value = List.from(operationsNotifier.value)
      ..add(operation);
  }

  void addOperationName(String operationName) {
    Operation operation = Operation(operationName: operationName);
    operationsNotifier.value = List.from(operationsNotifier.value)
      ..add(operation);
  }

  void removeOperation(Operation operation) {
    operationsNotifier.value = List.from(operationsNotifier.value)
      ..remove(operation);
  }
}
