import 'dart:math';

import 'package:contrapp/common_tiles/super_title.dart';
import 'package:contrapp/custom_navbar.dart';
import 'package:contrapp/main_helpers/file_dialog_guard.dart';
import 'package:contrapp/object/contract_calendar.dart';
import 'package:contrapp/object/equipment.dart';
import 'package:flutter/material.dart';
import 'package:contrapp/common_tiles/bouncy_action_button.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'dart:convert';
import 'package:contrapp/main.dart';
import 'package:intl/intl.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    double widthFactor = MediaQuery.of(context).size.width / 1920;
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(max(100 * widthFactor, 100)),
        child: CustomNavbar(height: max(100 * widthFactor, 100)),
      ),
      body: Center(
        child: SizedBox(
          width: max(1000 * MediaQuery.of(context).size.width / 1920, 1000),
          height: MediaQuery.of(context).size.height - 100,
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                const SizedBox(
                  height: 20,
                ),
                SizedBox(
                  height: 120,
                  child: TravelButton(
                    color: Colors.red,
                    icon: Icons.exit_to_app,
                    label: "Quitter l'application",
                    height: 100,
                    width: 1000,
                    roundedBorder: 30,
                    textSize: 50,
                    actionFunction: () => buttonQuitApp(context),
                    scaleWidthFactor: 2,
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: <Widget>[
                    TravelButton(
                      color: Colors.amber,
                      icon: Icons.file_upload,
                      label: 'Charger un contrat existant',
                      actionFunction: () => loadContractData(null, null),
                      link: '/common',
                      height: 300,
                      width: 500,
                      roundedBorder: 30,
                      textSize: 50,
                      scaleWidthFactor: 2,
                      showSnackBar: true,
                      snackBarMessage: 'Contrat chargé avec succès',
                      errorSnackBarMessage:
                          'Le contrat n’a pas pu être chargé.',
                      busyListenable: fileDialogOpenNotifier,
                      busyLabel: 'Ouverture...',
                    ),
                    const TravelButton(
                      color: Colors.green,
                      icon: Icons.create,
                      label: 'Créer un nouveau contrat',
                      link: '/common',
                      height: 300,
                      width: 500,
                      roundedBorder: 30,
                      textSize: 50,
                      scaleWidthFactor: 2,
                    ),
                  ],
                ),
                const SizedBox(
                  height: 20,
                ),
                const SuperTitle(
                    title: "Ouverts Récemment", color: Colors.grey),
                const Divider(),
                ...oldContractPaths.keys.toList().reversed.map((key) {
                  return Column(
                    children: [
                      InkWell(
                        onTap: () async {
                          bool asLoaded = await loadContractData(
                              oldContractPaths[key]?['path'], context);
                          if (!context.mounted) {
                            return;
                          }
                          if (asLoaded) Navigator.pushNamed(context, '/common');
                        },
                        child: ListTile(
                          leading: const Icon(
                            Icons.insert_drive_file,
                            size: 30,
                          ), // Ajout de l'icône de fichier
                          title: Row(
                            children: [
                              Text(key,
                                  style: const TextStyle(
                                      fontSize:
                                          20)), // Ajout du nom du f ichier
                              const Spacer(),
                              Text(
                                  oldContractPaths[key]?['date'] != null
                                      ? DateFormat('yyyy-MM-dd HH:mm').format(
                                          DateTime.parse(
                                              oldContractPaths[key]!['date']!))
                                      : '',
                                  style: const TextStyle(
                                      fontSize:
                                          15)), // Ajout de la date de dernière modification
                            ],
                          ),
                        ),
                      ),
                      const Divider(), // Ajout du trait entre les tiles
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Fonction pour charger les données
  Future<bool> loadContractData(
      String? contractPath, BuildContext? context) async {
    FilePickerResult? contract;
    String? contractJsonData;
    if (contractPath == null) {
      final defaultDirectory = contractRootDirectory();
      if (!await defaultDirectory.exists()) {
        await defaultDirectory.create(recursive: true);
      }
      contract = await runWithFileDialogLock(
        () => FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['cntrt'],
          initialDirectory: defaultDirectory.absolute.path,
        ),
      );
      if (contract != null && contract.files.single.path != null) {
        contractPath = contract.files.single.path!;
        File file = File(contract.files.single.path!);
        contractJsonData = await file.readAsString();
      }
    } else {
      try {
        File file = File(contractPath);

        contractJsonData = await file.readAsString();
        // Traitez les données du fichier ici
      } catch (e) {
        if (context == null || !context.mounted) {
          return false;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Aucun fichier trouvé'),
          ),
        );
        return false;
      }
    }

    if (contractJsonData == null) {
      return false;
    }

    try {
      final decoded = jsonDecode(contractJsonData);
      if (decoded is! Map) {
        return false;
      }

      final data = Map<String, dynamic>.from(decoded);
      final rawEquipments = data['equipPicked'];
      final loadedEquipments = rawEquipments is List
          ? rawEquipments
              .whereType<Map>()
              .map(
                (equipment) =>
                    Equipment.fromJson(Map<String, dynamic>.from(equipment)),
              )
              .toList()
          : <Equipment>[];

      // On prépare toutes les données avant de remplacer le contrat courant :
      // un fichier illisible ne doit jamais effacer le travail en cours.
      final normalizedVariables = resetVariablesContrat()..addAll(data);
      if (!data.containsKey('imageList') && data.containsKey('attachList')) {
        normalizedVariables['imageList'] = data['attachList'];
      }
      final rawVersion = normalizedVariables['versionContrat'];
      final parsedVersion = rawVersion is num
          ? rawVersion.toInt()
          : int.tryParse(rawVersion?.toString() ?? '');
      normalizedVariables['versionContrat'] =
          (parsedVersion ?? 1).clamp(0, 1 << 31).toInt() + 1;

      resetAppData();
      variablesContrat = normalizedVariables;
      removeLegacyOnCallData();
      ensureContractorAddressSelection();
      ensureContractDurationSelection();
      ensureContractSignerSelection();
      ensureContractAnnexStructure();
      ensureContractComplementStructure();
      ensureImageListStructure();

      equipPicked.equipList = loadedEquipments;
      tauxHoraire = tauxHoraire;
      customTva = customTva;

      // On vérifie la structure du calendrier, et ajoute les champs manquants si nécessaire
      selectedCalendar = normalizeSelectedCalendar(
        data['selectedCalendar'],
        equipPicked.equipList,
      );
      recomputeContractTotalsFromMachines();
      if (contractPath != null) {
        addContractToHistoric(generateNomFichier(), contractPath);
        await modifyApp();
      }
      return true;
    } catch (_) {
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Le fichier de contrat est illisible.'),
          ),
        );
      }
      return false;
    }
  }

  void buttonQuitApp(BuildContext context) async {
    bool shouldClose = await showExitDialog(context);
    if (shouldClose) {
      exit(0);
    }
  }
}
