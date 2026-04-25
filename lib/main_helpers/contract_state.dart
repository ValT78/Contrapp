import 'package:contrapp/object/annex.dart';
import 'package:contrapp/object/complement.dart';
import 'package:contrapp/object/contract_calendar.dart';
import 'package:contrapp/object/equipment.dart';
import 'package:contrapp/object/equip_list.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

final ValueNotifier<double> tauxHoraireNotifier = ValueNotifier<double>(0);
final ValueNotifier<double> hoursOfWorkNotifier = ValueNotifier<double>(0);

// Montant HT (et TTC) du contrat
final ValueNotifier<int> montantHTNotifier = ValueNotifier<int>(0);
final ValueNotifier<int> montantTTCNotifier = ValueNotifier<int>(0);
final ValueNotifier<int> totalHTNotifier = ValueNotifier<int>(0);

double _readContractDouble(dynamic rawValue, {double fallback = 0.0}) {
  if (rawValue is num) {
    return rawValue.toDouble();
  }

  return fallback;
}

double _roundPrice(double value) {
  return double.parse(value.toStringAsFixed(2));
}

double get tauxHoraire {
  return _readContractDouble(variablesContrat['tauxHoraire']);
}

set tauxHoraire(double value) {
  variablesContrat['tauxHoraire'] = value;
  tauxHoraireNotifier.value = value;
}

double get montantHT {
  return _readContractDouble(variablesContrat['montantHT']);
}

set montantHT(double value) {
  variablesContrat['montantHT'] = value;
  montantHTNotifier.value = value.ceil();
  recomputeContractPriceTotals();
}

double get montantAstreinte {
  return _readContractDouble(variablesContrat['montantAstreinte']);
}

set montantAstreinte(double value) {
  variablesContrat['montantAstreinte'] = value;
  recomputeContractPriceTotals();
}

set totalHT(double value) {
  totalHTNotifier.value = value.ceil();
  variablesContrat['totalHT'] = value;
}

double get totalHT {
  return _readContractDouble(variablesContrat['totalHT']);
}

double get customTva {
  return _readContractDouble(variablesContrat['customTva'], fallback: 20.0);
}

set customTva(double value) {
  variablesContrat['customTva'] = value;
  recomputeContractPriceTotals();
}

set montantTTC(double value) {
  montantTTCNotifier.value = value.ceil();
  variablesContrat['montantTTC'] = value;
}

double get montantTTC {
  return _readContractDouble(variablesContrat['montantTTC']);
}

EquipList equipToPick =
    EquipList(isModifyingApp: true); // Votre liste d'équipements
EquipList equipPicked = EquipList(); // Votre liste d'équipements sélectionnés

SelectedCalendarData get selectedCalendar {
  final rawCalendar = variablesContrat['selectedCalendar'];
  if (rawCalendar is SelectedCalendarData) {
    // Les données sont déjà dans le format attendu. Juste une vérification de type, pas plus de code que ça
    return rawCalendar;
  }

  final normalized = <String, EquipmentCalendarData>{};
  if (rawCalendar is Map) {
    // Si on a les mois pour l'équipement, on vérifie qu'on a aussi les mois pour les opérations, sinon on les ajoute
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

// Liste des photos à attacher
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

// Alias de compatibilité pour l'ancien nom attachList.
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

  final normalized = ContractComplement.fromJson(rawComplement);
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

  contractComplement = ContractComplement.fromJson(rawComplement);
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

double get complementServicesTotalHt {
  return _roundPrice(
    contractComplement.displayableServices.fold<double>(
      0,
      (sum, service) => sum + service.priceHt,
    ),
  );
}

double get complementBaseTotalHt {
  return _roundPrice(montantHT + montantAstreinte + complementServicesTotalHt);
}

double get complementBaseTotalTtc {
  return _roundPrice(complementBaseTotalHt * (1 + customTva / 100));
}

double calculateOptionTheoreticalSingleTtc(int optionIndex) {
  if (optionIndex == 1) {
    return complementBaseTotalTtc;
  }

  final option = getContractComplementOption(optionIndex);
  return _roundPrice(complementBaseTotalTtc * option.coefficient / 100);
}

double calculateOptionTheoreticalMonthlyTtc(int optionIndex) {
  if (optionIndex == 1) {
    final option1 = getContractComplementOption(1);
    return _roundPrice(
      complementBaseTotalTtc * option1.coefficient / 100 / 12,
    );
  }

  final option = getContractComplementOption(optionIndex);
  return _roundPrice(
    calculateOptionTheoreticalMonthlyTtc(1) * option.coefficient / 100,
  );
}

double calculateDisplayedOptionSingleTtc(int optionIndex) {
  final option = getContractComplementOption(optionIndex);
  return option.actualSinglePriceTtc ??
      calculateOptionTheoreticalSingleTtc(optionIndex);
}

double calculateDisplayedOptionMonthlyTtc(int optionIndex) {
  final option = getContractComplementOption(optionIndex);
  return option.actualMonthlyPriceTtc ??
      calculateOptionTheoreticalMonthlyTtc(optionIndex);
}

void recomputeContractPriceTotals() {
  totalHT = complementBaseTotalHt;
  montantTTC = complementBaseTotalTtc;
}

String formatEuroAmount(double value) {
  final roundedValue = _roundPrice(value);
  if (roundedValue == roundedValue.roundToDouble()) {
    return roundedValue.toInt().toString();
  }

  return roundedValue.toStringAsFixed(2).replaceAll('.', ',');
}

Map<String, Map<String, String>> oldContractPaths = {};
List<String> equipInformations = [];

const String contractorAddressLineDelimiter = '|';
List<String> contractorAddresses = <String>[];

String _initialContractorAddressSelection() {
  return contractorAddresses.isNotEmpty ? contractorAddresses.first : '';
}

List<String> contractDurations = <String>[];

String _initialContractDurationSelection() {
  return contractDurations.isNotEmpty ? contractDurations.first : '';
}

List<String> contractSigners = <String>[];

String _initialContractSignerSelection() {
  return contractSigners.isNotEmpty ? contractSigners.first : '';
}

// Pour ouvrir le bouton s'il y en a
bool hasCustomTva = false;

Map<String, dynamic> variablesContrat = resetVariablesContrat();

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
    'hasAstreinte': false,
    'hasCustomTva': false,
    'montantAstreinte': 0.0,
    'tauxHoraire': 0.0,
    'selectedCalendar': <String, Map<String, dynamic>>{},
  };
}
