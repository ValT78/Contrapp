import 'package:contrapp/object/annex.dart';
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

double get tauxHoraire {
  return variablesContrat['tauxHoraire'];
}

set tauxHoraire(double value) {
  variablesContrat['tauxHoraire'] = value;
  tauxHoraireNotifier.value = value;
}

double get montantHT {
  return variablesContrat['montantHT'];
}

set montantHT(double value) {
  variablesContrat['montantHT'] = value;
  montantHTNotifier.value = value.ceil();
  totalHT = value + montantAstreinte;
  montantTTC = totalHTNotifier.value * (1 + variablesContrat['customTva'] / 100)
      as double;
}

double get montantAstreinte {
  return variablesContrat['montantAstreinte'];
}

set montantAstreinte(double value) {
  variablesContrat['montantAstreinte'] = value;
  totalHT = value + montantHT;
  montantTTC = totalHTNotifier.value * (1 + variablesContrat['customTva'] / 100)
      as double;
}

set totalHT(double value) {
  totalHTNotifier.value = value.ceil();
  variablesContrat['totalHT'] = value;
}

double get customTva {
  return variablesContrat['customTva'];
}

set customTva(double value) {
  variablesContrat['customTva'] = value;
  montantTTC = totalHTNotifier.value * (1 + value / 100);
}

set montantTTC(double value) {
  montantTTCNotifier.value = value.ceil();
  variablesContrat['montantTTC'] = value;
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

Map<String, Map<String, String>> oldContractPaths = {};
List<String> equipInformations = [];

const String contractorAddressLineDelimiter = '|';
List<String> contractorAddresses = <String>[];

String _initialContractorAddressSelection() {
  return contractorAddresses.isNotEmpty ? contractorAddresses.first : '';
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
    'imageList': <String>[],
    'contractAnnex': ContractAnnex(),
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
