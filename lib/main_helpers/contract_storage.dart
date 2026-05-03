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

Future<void> loadAppData() async {
  final targetFile = _findContrappFile();
  if (targetFile == null) {
    return;
  }

  final jsonData = await targetFile.readAsString();
  try {
    final Map<String, dynamic> data = jsonDecode(jsonData);
    equipToPick.equipList.addAll(
      List<Equipment>.from(
        data['equipToPick'].map((equipment) => Equipment.fromJson(equipment)),
      ),
    );
    if (data['oldContractPaths'] == null || data['oldContractPaths'].isEmpty) {
      oldContractPaths = {};
    } else {
      oldContractPaths = Map<String, Map<String, String>>.from(
        data['oldContractPaths'].map(
          (key, value) => MapEntry(key, Map<String, String>.from(value)),
        ),
      );
    }
    equipInformations = List<String>.from(data['equipInformation'] ?? []);
    contractorAddresses = loadContractorAddresses(data);
    ensureContractorAddressSelection();
    contractDurations = loadContractDurations(data);
    ensureContractDurationSelection();
    contractSigners = loadContractSigners(data);
    ensureContractSignerSelection();
  } catch (e) {
    // Handle decoding error
    debugPrint('Error decoding JSON data: $e');
  }
}

Future<bool> saveContract() async {
  syncContractCalendarWithSelectedEquipments();
  variablesContrat['equipPicked'] = equipPicked.equipList;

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

void addContractToHistoric(String fileName, String filePath) {
  // Obtenir la date actuelle
  final currentDate = DateTime.now().toIso8601String();

  // Ajouter le fichier avec la date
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

// Enregistre les modifications qui ont été effectuées dans la page des équipements de manière définitive dans un .contrapp
Future<void> modifyApp() async {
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
  final files = projectDir.listSync(recursive: false);

  for (final file in files) {
    if (file is File && file.path.endsWith('.contrapp')) {
      return file;
    }
  }

  return null;
}
