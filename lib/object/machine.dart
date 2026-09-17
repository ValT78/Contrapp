import 'package:flutter/foundation.dart' show ValueNotifier;

class Machine extends Object {
  ValueNotifier<String> information;
  int number;
  int visitsPerYear;
  int minutesExpected;

  final ValueNotifier<int> priceNotifier = ValueNotifier<int>(0);

  final ValueNotifier<double> hoursExpectedNotifier = ValueNotifier<double>(0);

  Machine({
    String information = "",
    String marque = "",
    int visitsPerYear = 1,
    int minutesExpected = 0,
    int number = 1,
  })  : information = ValueNotifier<String>(information),
        visitsPerYear = visitsPerYear.clamp(0, 1 << 31).toInt(),
        minutesExpected = minutesExpected.clamp(0, 1 << 31).toInt(),
        number = number.clamp(0, 1 << 31).toInt();

  Map<String, dynamic> toJson() {
    return {
      'information': information.value,
      'visitsPerYear': visitsPerYear,
      'minutesExpected': minutesExpected,
      'number': number,
    };
  }

  factory Machine.fromJson(Map<String, dynamic> json) {
    return Machine(
      information: json['information']?.toString() ?? '',
      visitsPerYear: _readNonNegativeInt(json['visitsPerYear'], fallback: 1),
      minutesExpected: _readNonNegativeInt(json['minutesExpected']),
      number: _readNonNegativeInt(json['number'], fallback: 1),
    );
  }

  Machine clone() {
    return Machine(
      information: information.value,
      visitsPerYear: visitsPerYear,
      minutesExpected: minutesExpected,
      number: number,
    );
  }
}

int _readNonNegativeInt(dynamic value, {int fallback = 0}) {
  final parsed = value is num ? value.toInt() : int.tryParse('$value');
  return (parsed ?? fallback).clamp(0, 1 << 31).toInt();
}
