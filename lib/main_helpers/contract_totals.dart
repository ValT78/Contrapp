import 'package:contrapp/main_helpers/contract_state.dart';
import 'package:contrapp/object/contract_calendar.dart';
import 'package:contrapp/object/machine.dart';

double _roundHours(double value) {
  return double.parse(value.toStringAsFixed(2));
}

void refreshMachineDerivedValues(Machine machine) {
  final hours = _roundHours(
    machine.minutesExpected * machine.number * machine.visitsPerYear / 60,
  );
  machine.hoursExpectedNotifier.value = hours;
  machine.priceNotifier.value = (hours * tauxHoraire).round();
}

void recomputeContractTotalsFromMachines() {
  double totalHours = 0;
  double materialAmount = 0;

  for (final equip in equipPicked.equipList) {
    for (final machine in equip.machines) {
      refreshMachineDerivedValues(machine);
      totalHours += machine.hoursExpectedNotifier.value;
      materialAmount += machine.priceNotifier.value;
    }
  }

  hoursOfWorkNotifier.value = _roundHours(totalHours);
  montantHT = materialAmount;
}

void syncContractCalendarWithSelectedEquipments() {
  syncSelectedCalendarWithEquipments(
    selectedCalendar,
    equipPicked.equipList,
  );
}

void updateMachineAndContractTotals(
  Machine machine, {
  int? number,
  int? visitsPerYear,
  int? minutesExpected,
}) {
  final previousHours = machine.hoursExpectedNotifier.value;
  final previousPrice = machine.priceNotifier.value;

  if (number != null) {
    machine.number = number.clamp(0, 1 << 31).toInt();
  }
  if (visitsPerYear != null) {
    machine.visitsPerYear = visitsPerYear.clamp(0, 1 << 31).toInt();
  }
  if (minutesExpected != null) {
    machine.minutesExpected = minutesExpected.clamp(0, 1 << 31).toInt();
  }

  refreshMachineDerivedValues(machine);

  hoursOfWorkNotifier.value = _roundHours(
    hoursOfWorkNotifier.value -
        previousHours +
        machine.hoursExpectedNotifier.value,
  );
  montantHT = montantHT - previousPrice + machine.priceNotifier.value;
}

void resetAppData() {
  variablesContrat = resetVariablesContrat();
  equipPicked.equipList.clear();
  imageList.clear();
  montantHT = 0.0;
  montantTTC = 0.0;
  totalHT = 0.0;
  tauxHoraire = 0.0;
  hoursOfWorkNotifier.value = 0.0;
}
