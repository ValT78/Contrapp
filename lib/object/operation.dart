import 'package:flutter/foundation.dart' show ValueNotifier;

class Operation extends Object {
  ValueNotifier<String> operationNameNotifier;
  int visits;
  bool defaultSelected;

  Operation({
    required String operationName,
    int visits = 1,
    this.defaultSelected = false,
  })  : operationNameNotifier = ValueNotifier<String>(operationName),
        visits = visits.clamp(0, 1 << 31).toInt();

  Map<String, dynamic> toJson() {
    return {
      'operationName': operationNameNotifier.value,
      'visits': visits,
      'defaultSelected': defaultSelected,
    };
  }

  factory Operation.fromJson(Map<String, dynamic> json) {
    return Operation(
      operationName: json['operationName']?.toString() ?? '',
      visits: _readNonNegativeInt(json['visits'], fallback: 1),
      defaultSelected: json['defaultSelected'] == true,
    );
  }

  Operation clone() {
    return Operation(
      operationName: operationNameNotifier.value,
      visits: visits,
      defaultSelected: defaultSelected,
    );
  }
}

int _readNonNegativeInt(dynamic value, {int fallback = 0}) {
  final parsed = value is num ? value.toInt() : int.tryParse('$value');
  return (parsed ?? fallback).clamp(0, 1 << 31).toInt();
}
