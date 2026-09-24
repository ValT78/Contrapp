import 'package:contrapp/object/annex.dart';
import 'package:contrapp/object/complement.dart';
import 'package:contrapp/object/contract_calendar.dart';
import 'package:contrapp/object/equipment.dart';
import 'package:contrapp/object/equip_list.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

const String contractorAddressLineDelimiter = '|';

// Notificateurs consommés par les widgets de synthèse des montants.
final ValueNotifier<double> tauxHoraireNotifier = ValueNotifier<double>(0);
final ValueNotifier<double> hoursOfWorkNotifier = ValueNotifier<double>(0);
final ValueNotifier<int> montantHTNotifier = ValueNotifier<int>(0);
final ValueNotifier<int> montantTTCNotifier = ValueNotifier<int>(0);
final ValueNotifier<int> totalHTNotifier = ValueNotifier<int>(0);

// État partagé : catalogue de l'application, préférences réutilisables et
// contrat en cours. Les listes précèdent le contrat afin d'en définir les
// sélections initiales.
EquipList equipToPick = EquipList(isModifyingApp: true);
EquipList equipPicked = EquipList();
Map<String, Map<String, String>> oldContractPaths = {};
List<String> equipInformations = [];
List<String> contractorAddresses = <String>[];
List<String> contractDurations = <String>[];
List<String> contractSigners = <String>[];
bool hasCustomTva = false;
Map<String, dynamic> variablesContrat = resetVariablesContrat();

double _readContractDouble(dynamic rawValue, {double fallback = 0.0}) {
  if (rawValue is num) {
    return rawValue.toDouble().clamp(0, double.infinity).toDouble();
  }

  if (rawValue is String) {
    final parsed = double.tryParse(rawValue.replaceAll(',', '.').trim());
    if (parsed != null) {
      return parsed.clamp(0, double.infinity).toDouble();
    }
  }

  return fallback;
}

double _roundPrice(double value) {
  return double.parse(value.toStringAsFixed(2));
}

// Ces accesseurs maintiennent simultanément la valeur persistée et les
// notificateurs observés par l'interface. Ils sont le point d'écriture des
// montants du contrat.
double get tauxHoraire {
  return _readContractDouble(variablesContrat['tauxHoraire']);
}

set tauxHoraire(double value) {
  final normalizedValue = value.clamp(0, double.infinity).toDouble();
  variablesContrat['tauxHoraire'] = normalizedValue;
  tauxHoraireNotifier.value = normalizedValue;
}

double get montantHT {
  return _readContractDouble(variablesContrat['montantHT']);
}

set montantHT(double value) {
  final normalizedValue = value.clamp(0, double.infinity).toDouble();
  variablesContrat['montantHT'] = normalizedValue;
  montantHTNotifier.value = normalizedValue.round();
  recomputeContractPriceTotals();
}

set totalHT(double value) {
  final normalizedValue = value.clamp(0, double.infinity).toDouble();
  totalHTNotifier.value = normalizedValue.round();
  variablesContrat['totalHT'] = normalizedValue;
}

double get totalHT {
  return _readContractDouble(variablesContrat['totalHT']);
}

double get customTva {
  return _readContractDouble(variablesContrat['customTva'], fallback: 20.0);
}

set customTva(double value) {
  variablesContrat['customTva'] = value.clamp(0, double.infinity).toDouble();
  recomputeContractPriceTotals();
}

set montantTTC(double value) {
  final normalizedValue = value.clamp(0, double.infinity).toDouble();
  montantTTCNotifier.value = normalizedValue.round();
  variablesContrat['montantTTC'] = normalizedValue;
}

double get montantTTC {
  return _readContractDouble(variablesContrat['montantTTC']);
}

// Le calendrier peut provenir d'un JSON non typé. Cette normalisation légère
// conserve les données chargées ; la synchronisation complète intervient quand
// la liste d'équipements est connue.
SelectedCalendarData get selectedCalendar {
  final rawCalendar = variablesContrat['selectedCalendar'];
  if (rawCalendar is SelectedCalendarData) {
    return rawCalendar;
  }

  final normalized = <String, EquipmentCalendarData>{};
  if (rawCalendar is Map) {
    for (final entry in rawCalendar.entries) {
      normalized[entry.key.toString()] = entry.value is Map
          ? Map<String, dynamic>.from(entry.value as Map)
          : <String, dynamic>{};
    }
  }

  variablesContrat['selectedCalendar'] = normalized;
  return normalized;
}

set selectedCalendar(SelectedCalendarData calendar) {
  variablesContrat['selectedCalendar'] = calendar;
}

List<String> _normalizeImageList(dynamic rawList) {
  if (rawList is! List) {
    return <String>[];
  }

  return rawList.map((image) => image.toString()).toList();
}

// `attachList` est l'ancien nom sauvegardé. Toute lecture le migre en mémoire
// vers `imageList` afin que les prochains enregistrements aient un seul format.
List<String> get imageList {
  final normalized = _normalizeImageList(
    variablesContrat['imageList'] ?? variablesContrat['attachList'],
  );
  variablesContrat['imageList'] = normalized;
  variablesContrat.remove('attachList');
  return normalized;
}

set imageList(List<String> list) {
  variablesContrat['imageList'] = list;
  variablesContrat.remove('attachList');
}

List<String> get attachList {
  return imageList;
}

set attachList(List<String> list) {
  imageList = list;
}

void ensureImageListStructure() {
  imageList = _normalizeImageList(
    variablesContrat['imageList'] ?? variablesContrat['attachList'],
  );
}

// Les annexes et compléments sont réhydratés à la demande : un contrat chargé
// depuis JSON devient un modèle typé sans imposer de migration de fichier.
ContractAnnex get contractAnnex {
  final rawAnnex = variablesContrat['contractAnnex'];
  if (rawAnnex is ContractAnnex) {
    return rawAnnex;
  }

  final normalized = ContractAnnex.fromJson(rawAnnex);
  variablesContrat['contractAnnex'] = normalized;
  return normalized;
}

set contractAnnex(ContractAnnex annex) {
  variablesContrat['contractAnnex'] = annex;
}

void ensureContractAnnexStructure() {
  final rawAnnex = variablesContrat['contractAnnex'];
  if (rawAnnex is ContractAnnex) {
    return;
  }

  contractAnnex = ContractAnnex.fromJson(rawAnnex);
}

ContractComplement get contractComplement {
  final rawComplement = variablesContrat['contractComplement'];
  if (rawComplement is ContractComplement) {
    return rawComplement;
  }

  final normalized = ContractComplement.fromJson(
    rawComplement,
    legacyTvaRate: customTva,
  );
  variablesContrat['contractComplement'] = normalized;
  return normalized;
}

set contractComplement(ContractComplement complement) {
  variablesContrat['contractComplement'] = complement;
}

void ensureContractComplementStructure() {
  final rawComplement = variablesContrat['contractComplement'];
  if (rawComplement is ContractComplement) {
    return;
  }

  contractComplement = ContractComplement.fromJson(
    rawComplement,
    legacyTvaRate: customTva,
  );
}

List<ComplementOption> get contractComplementOptions {
  final complement = contractComplement;
  return <ComplementOption>[
    complement.option1,
    complement.option2,
    complement.option3,
  ];
}

ComplementOption getContractComplementOption(int optionIndex) {
  switch (optionIndex) {
    case 1:
      return contractComplement.option1;
    case 2:
      return contractComplement.option2;
    case 3:
      return contractComplement.option3;
    default:
      throw ArgumentError.value(optionIndex, 'optionIndex');
  }
}

// Les prix théoriques constituent la base de calcul HT commune. Les prix
// saisis explicitement restent des surcharges d'affichage et ne modifient
// jamais cette base.
double get complementServicesTotalHt {
  return _roundPrice(
    contractComplement.displayableServices.fold<double>(
      0,
      (sum, service) => sum + service.priceHt,
    ),
  );
}

double get complementBaseTotalHt {
  return _roundPrice(montantHT + complementServicesTotalHt);
}

double get complementBaseTotalTtc {
  return _roundPrice(complementBaseTotalHt * (1 + customTva / 100));
}

double calculateOptionTheoreticalSingleHt(int optionIndex) {
  if (optionIndex == 1) {
    return complementBaseTotalHt;
  }

  final option = getContractComplementOption(optionIndex);
  return _roundPrice(complementBaseTotalHt * option.coefficient / 100);
}

double calculateOptionTheoreticalMonthlyHt(int optionIndex) {
  final monthlyCoefficient = getContractComplementOption(1).coefficient;
  final optionCoefficient = optionIndex == 1
      ? 100.0
      : getContractComplementOption(optionIndex).coefficient;
  return _roundPrice(
    complementBaseTotalHt *
        monthlyCoefficient /
        100 /
        12 *
        optionCoefficient /
        100,
  );
}

double calculateDisplayedOptionSingleHt(int optionIndex) {
  final option = getContractComplementOption(optionIndex);
  return option.actualSinglePriceHt ??
      calculateOptionTheoreticalSingleHt(optionIndex);
}

double calculateDisplayedOptionMonthlyHt(int optionIndex) {
  final option = getContractComplementOption(optionIndex);
  return option.actualMonthlyPriceHt ??
      calculateOptionTheoreticalMonthlyHt(optionIndex);
}

double calculatePriceTtc(double priceHt) {
  return _roundPrice(priceHt * (1 + customTva / 100));
}

void recomputeContractPriceTotals() {
  totalHT = complementBaseTotalHt;
  montantTTC = complementBaseTotalTtc;
}

String formatEuroAmount(double value) {
  return value.clamp(0, double.infinity).round().toString();
}

String formatDecimalNumber(double value) {
  final normalizedValue = value.clamp(0, double.infinity).toDouble();
  if (normalizedValue == normalizedValue.roundToDouble()) {
    return normalizedValue.toInt().toString();
  }

  return normalizedValue.toString().replaceAll('.', ',');
}

// Les anciens contrats peuvent encore contenir ces propriétés. Elles sont
// ignorées puis retirées en mémoire afin de ne pas les réenregistrer.
void removeLegacyOnCallData() {
  variablesContrat
    ..remove('hasAstreinte')
    ..remove('montantAstreinte');
}

String _initialContractorAddressSelection() {
  return contractorAddresses.isNotEmpty ? contractorAddresses.first : '';
}

String _initialContractDurationSelection() {
  return contractDurations.isNotEmpty ? contractDurations.first : '';
}

String _initialContractSignerSelection() {
  return contractSigners.isNotEmpty ? contractSigners.first : '';
}

// Toute nouvelle clé persistée doit être ajoutée ici avec une valeur par
// défaut, afin que les contrats et configurations plus anciens restent lisibles.
Map<String, dynamic> resetVariablesContrat() {
  return {
    'entreprise': '',
    'adresse1': '',
    'adresse2': '',
    'adressePrestataire': _initialContractorAddressSelection(),
    'matricule': '',
    'capital': '',
    'date': DateFormat('dd/MM/yyyy').format(DateTime.now()),
    'versionContrat': 1,
    'dureeContrat': _initialContractDurationSelection(),
    'nomSignataire': _initialContractSignerSelection(),
    'imageList': <String>[],
    'contractAnnex': ContractAnnex(),
    'contractComplement': ContractComplement(),
    'equipPicked': <Equipment>[],
    'montantHT': 0.0,
    'montantTTC': 0.0,
    'totalHT': 0.0,
    'customTva': 20.0,
    'hasCustomTva': false,
    'tauxHoraire': 0.0,
    'selectedCalendar': <String, Map<String, dynamic>>{},
  };
}
