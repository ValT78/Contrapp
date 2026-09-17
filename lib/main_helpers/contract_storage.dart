import 'dart:convert';
import 'dart:io';

import 'package:contrapp/main_helpers/contract_address_helpers.dart';
import 'package:contrapp/main_helpers/contract_duration_helpers.dart';
import 'package:contrapp/main_helpers/contract_signer_helpers.dart';
import 'package:contrapp/main_helpers/contract_state.dart';
import 'package:contrapp/main_helpers/contract_totals.dart';
import 'package:contrapp/object/equipment.dart';
import 'package:flutter/foundation.dart';

const int maxRecentContractRecords = 100;

// Les valeurs proposées sont normalisées avant d'être conservées. Le premier
// élément de chaque liste est la valeur sélectionnée par défaut pour un contrat.
Future<bool> addContractorAddress(String address) async {
  final normalizedAddress = normalizeContractorAddress(address);
  if (normalizedAddress.isEmpty) {
    return false;
  }

  if (!contractorAddresses.contains(normalizedAddress)) {
    contractorAddresses.add(normalizedAddress);
  }
  selectContractorAddress(normalizedAddress);
  await modifyApp();
  return true;
}

Future<void> removeContractorAddress(String address) async {
  final normalizedAddress = normalizeContractorAddress(address);
  contractorAddresses.remove(normalizedAddress);

  final currentAddress = normalizeContractorAddress(
    variablesContrat['adressePrestataire']?.toString() ?? '',
  );
  if (currentAddress == normalizedAddress) {
    variablesContrat['adressePrestataire'] =
        contractorAddresses.isNotEmpty ? contractorAddresses.first : '';
  }

  await modifyApp();
}

Future<bool> setDefaultContractorAddress(String address) async {
  final normalizedAddress = normalizeContractorAddress(address);
  if (normalizedAddress.isEmpty ||
      !contractorAddresses.contains(normalizedAddress)) {
    return false;
  }

  contractorAddresses.remove(normalizedAddress);
  contractorAddresses.insert(0, normalizedAddress);
  await modifyApp();
  return true;
}

// Les durées suivent les mêmes règles de sélection que les adresses, mais sont
// persistées séparément afin de rester modifiables indépendamment.
Future<bool> addContractDuration(String duration) async {
  final normalizedDuration = normalizeContractDuration(duration);
  if (normalizedDuration.isEmpty) {
    return false;
  }

  if (!contractDurations.contains(normalizedDuration)) {
    contractDurations.add(normalizedDuration);
  }
  selectContractDuration(normalizedDuration);
  await modifyApp();
  return true;
}

Future<void> removeContractDuration(String duration) async {
  final normalizedDuration = normalizeContractDuration(duration);
  contractDurations.remove(normalizedDuration);

  final currentDuration = normalizeContractDuration(
    variablesContrat['dureeContrat']?.toString() ?? '',
  );
  if (currentDuration == normalizedDuration) {
    variablesContrat['dureeContrat'] =
        contractDurations.isNotEmpty ? contractDurations.first : '';
  }

  await modifyApp();
}

Future<bool> setDefaultContractDuration(String duration) async {
  final normalizedDuration = normalizeContractDuration(duration);
  if (normalizedDuration.isEmpty ||
      !contractDurations.contains(normalizedDuration)) {
    return false;
  }

  contractDurations.remove(normalizedDuration);
  contractDurations.insert(0, normalizedDuration);
  await modifyApp();
  return true;
}

// La liste des signataires est une préférence d'application ; sa modification
// ne réécrit pas les contrats déjà enregistrés.
Future<bool> addContractSigner(String signer) async {
  final normalizedSigner = normalizeContractSigner(signer);
  if (normalizedSigner.isEmpty) {
    return false;
  }

  if (!contractSigners.contains(normalizedSigner)) {
    contractSigners.add(normalizedSigner);
  }
  selectContractSigner(normalizedSigner);
  await modifyApp();
  return true;
}

Future<void> removeContractSigner(String signer) async {
  final normalizedSigner = normalizeContractSigner(signer);
  contractSigners.remove(normalizedSigner);

  final currentSigner = normalizeContractSigner(
    variablesContrat['nomSignataire']?.toString() ?? '',
  );
  if (currentSigner == normalizedSigner) {
    variablesContrat['nomSignataire'] =
        contractSigners.isNotEmpty ? contractSigners.first : '';
  }

  await modifyApp();
}

Future<bool> setDefaultContractSigner(String signer) async {
  final normalizedSigner = normalizeContractSigner(signer);
  if (normalizedSigner.isEmpty || !contractSigners.contains(normalizedSigner)) {
    return false;
  }

  contractSigners.remove(normalizedSigner);
  contractSigners.insert(0, normalizedSigner);
  await modifyApp();
  return true;
}

// Charge uniquement la configuration partagée. Les clés optionnelles des
// anciennes versions sont ensuite normalisées par leurs helpers respectifs.
Future<void> loadAppData() async {
  final targetFile = _findContrappFile();
  if (targetFile == null) {
    return;
  }

  try {
    final decoded = jsonDecode(await targetFile.readAsString());
    if (decoded is! Map) {
      return;
    }
    final data = Map<String, dynamic>.from(decoded);
    final rawEquipments = data['equipToPick'];
    final loadedEquipments = rawEquipments is List
        ? rawEquipments
            .whereType<Map>()
            .map(
              (equipment) =>
                  Equipment.fromJson(Map<String, dynamic>.from(equipment)),
            )
            .toList()
        : <Equipment>[];

    final loadedHistory = <String, Map<String, String>>{};
    final rawHistory = data['oldContractPaths'];
    if (rawHistory is Map) {
      for (final entry in rawHistory.entries) {
        if (entry.value is! Map) continue;
        loadedHistory[entry.key.toString()] = (entry.value as Map).map(
          (key, value) => MapEntry(key.toString(), value.toString()),
        );
      }
    }

    final rawInformations = data['equipInformation'];
    final loadedInformations = rawInformations is List
        ? rawInformations.map((value) => value.toString()).toList()
        : <String>[];

    equipToPick.equipList = loadedEquipments;
    oldContractPaths = loadedHistory;
    equipInformations = loadedInformations;
    contractorAddresses = loadContractorAddresses(data);
    ensureContractorAddressSelection();
    contractDurations = loadContractDurations(data);
    ensureContractDurationSelection();
    contractSigners = loadContractSigners(data);
    ensureContractSignerSelection();
  } catch (e) {
    // Une configuration illisible ne doit pas empêcher l'ouverture de l'app.
    debugPrint('Error decoding JSON data: $e');
  }
}

Future<bool> saveContract() async {
  // Le calendrier et les équipements sont liés : les synchroniser avant la
  // sérialisation évite d'enregistrer des entrées devenues orphelines.
  syncContractCalendarWithSelectedEquipments();
  variablesContrat['equipPicked'] = equipPicked.equipList;
  removeLegacyOnCallData();

  final jsonData = jsonEncode(variablesContrat);
  final fileName = generateNomFichier();
  final file = contractSaveFile();
  final parent = file.parent;
  if (!await parent.exists()) {
    await parent.create(recursive: true);
  }

  await file.writeAsString(jsonData);
  addContractToHistoric(fileName, file.path);
  await modifyApp();
  return true;
}

// L'historique référence les fichiers récents ; sa taille est limitée sans
// jamais supprimer les contrats présents sur le disque.
void addContractToHistoric(String fileName, String filePath) {
  final currentDate = DateTime.now().toIso8601String();

  oldContractPaths[fileName] = {
    'path': filePath,
    'date': currentDate,
  };

  trimRecentContractHistoric();
}

bool trimRecentContractHistoric() {
  if (oldContractPaths.length <= maxRecentContractRecords) {
    return false;
  }

  final recentContractsByOldestDate = oldContractPaths.entries.toList()
    ..sort((a, b) {
      final aDate = a.value['date'];
      final bDate = b.value['date'];
      if (aDate == null && bDate == null) {
        return 0;
      }
      if (aDate == null) {
        return -1;
      }
      if (bDate == null) {
        return 1;
      }
      return aDate.compareTo(bDate);
    });

  final recordsToRemove =
      recentContractsByOldestDate.length - maxRecentContractRecords;
  for (final entry in recentContractsByOldestDate.take(recordsToRemove)) {
    oldContractPaths.remove(entry.key);
  }

  return true;
}

String generateNumeroContrat() {
  final elements = variablesContrat['date'].split('/');
  final version = variablesContrat['versionContrat'].toString().padLeft(3, '0');

  return '${elements[2].substring(2)}${elements[1]}${elements[0]}$version';
}

String generateNomFichier() {
  return '${variablesContrat['entreprise']}-${generateNumeroContrat()}';
}

// Les segments de chemin sont dérivés des données client : les nettoyer ici
// garantit des noms valides sur Windows pour le contrat comme pour le PDF.
String sanitizePathSegment(String value, {String fallback = 'Contrat'}) {
  final sanitized = value
      .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .replaceAll(RegExp(r'[. ]+$'), '');

  if (sanitized.isEmpty) {
    return fallback;
  }

  return sanitized;
}

Directory contractRootDirectory() {
  return Directory('Contrat').absolute;
}

Directory contractClientDirectory() {
  final clientName = sanitizePathSegment(
    variablesContrat['entreprise']?.toString() ?? '',
    fallback: 'Client',
  );
  return Directory(
      '${contractRootDirectory().path}${Platform.pathSeparator}$clientName');
}

String contractFileBaseName() {
  return sanitizePathSegment(generateNomFichier());
}

File contractSaveFile() {
  return File(
    '${contractClientDirectory().path}${Platform.pathSeparator}${contractFileBaseName()}.cntrt',
  );
}

Directory pdfOutputDirectory() {
  return Directory(
    '${contractClientDirectory().path}${Platform.pathSeparator}${contractFileBaseName()}',
  );
}

File pdfOutputFile() {
  return File(
    '${pdfOutputDirectory().path}${Platform.pathSeparator}${contractFileBaseName()}.pdf',
  );
}

File? findRootCgvFile() {
  // Le tri rend le choix déterministe si plusieurs fichiers contiennent « cgv ».
  final rootFiles = Directory.current
      .listSync(recursive: false)
      .whereType<File>()
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  for (final file in rootFiles) {
    final name = file.uri.pathSegments.last.toLowerCase();
    if (name.contains('cgv')) {
      return file;
    }
  }

  return null;
}

// Le `.contrapp` ne contient que la configuration réutilisable de l'application,
// distincte des données du contrat enregistrées dans un `.cntrt`.
Future<void> modifyApp() async {
  trimRecentContractHistoric();
  final data = <String, dynamic>{
    'equipToPick': equipToPick.equipList.map((e) => e.toJson()).toList(),
    'oldContractPaths': oldContractPaths,
    'equipInformation': equipInformations,
    'contractorAddresses': contractorAddresses,
    'contractDurations': contractDurations,
    'contractSigners': contractSigners,
  };
  final jsonData = jsonEncode(data);
  final targetFile = _findContrappFile() ?? File('default.contrapp');
  await targetFile.writeAsString(jsonData);
}

File? _findContrappFile() {
  final projectDir = Directory.current;
  final files = projectDir.listSync(recursive: false)
    ..sort((a, b) => a.path.compareTo(b.path));

  for (final file in files) {
    if (file is File && file.path.endsWith('.contrapp')) {
      return file;
    }
  }

  return null;
}
