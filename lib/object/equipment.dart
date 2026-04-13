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
    return Equipment(
      equipName: json['equipName'],
      operations: json['operations']
          .map<Operation>((operation) => Operation.fromJson(operation))
          .toList(),
      machines: json['machines']
          .map<Machine>((machine) => Machine.fromJson(machine))
          .toList(),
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
