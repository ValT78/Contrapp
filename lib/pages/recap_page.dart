import 'dart:math';

import 'package:contrapp/common_tiles/number_indicator.dart';
import 'package:contrapp/common_tiles/super_title.dart';
import 'package:contrapp/common_tiles/variable_indicator.dart';
import 'package:contrapp/main.dart';
import 'package:flutter/material.dart';
import 'package:contrapp/custom_navbar.dart';
import 'package:contrapp/common_tiles/bouncy_action_button.dart';
import 'package:contrapp/create_pdf.dart';
import 'package:contrapp/pdf/pdf_template_error_dialog.dart';
import 'package:contrapp/pdf/pdf_template_help_dialog.dart';
import 'package:contrapp/specific_tiles/saved_value_picker.dart';

class RecapPage extends StatelessWidget {
  const RecapPage({super.key});

  int _getNumberOfMachines() {
    int count = 0;
    for (var equip in equipPicked.equipList) {
      count += equip.machines.length;
    }
    return count;
  }

  int _getNumberOfOperations() {
    int count = 0;
    for (var equip in equipPicked.equipList) {
      count += equip.operationsNotifier.value.length;
    }
    return count;
  }

  int _getNumberOfAttachments() {
    return imageList.length + contractAnnex.displayableSubtitles.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PreferredSize(
        preferredSize: Size.fromHeight(100),
        child: CustomNavbar(height: 100),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: SizedBox(
            width: max(1200 * MediaQuery.of(context).size.width / 1920, 1200),
            height: max(900 * MediaQuery.of(context).size.width / 1920, 900),
            child: Column(
              children: [
                const Spacer(),
                SuperTitle(
                  title: variablesContrat['entreprise'],
                  color: Colors.blue,
                  fontSize: 60,
                ),
                const Spacer(),
                Row(
                  children: [
                    NumberIndicator(
                      text: "Équipements",
                      number: _getNumberOfMachines(),
                      width: 300,
                      widthScaleFactor: 3,
                    ),
                    const Spacer(),
                    NumberIndicator(
                      text: "Opérations",
                      number: _getNumberOfOperations(),
                      width: 300,
                      widthScaleFactor: 3,
                    ),
                    const Spacer(),
                    NumberIndicator(
                      text: "Annexes",
                      number: _getNumberOfAttachments(),
                      width: 300,
                      widthScaleFactor: 3,
                    ),
                  ],
                ),
                const Spacer(),
                const SizedBox(height: 30),
                Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(40, 5, 45, 5),
                      child: IntrinsicHeight(
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                "Heure de Travail",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            VerticalDivider(
                              thickness: 2,
                              color: Colors.black,
                              indent: 2,
                              endIndent: 2,
                            ),
                            Expanded(
                              flex: 1,
                              child: Text(
                                "Main d'œuvre HT",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            VerticalDivider(
                              thickness: 2,
                              color: Colors.black,
                              indent: 2,
                              endIndent: 2,
                            ),
                            Expanded(
                              child: Text(
                                "Total HT",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            VerticalDivider(
                              thickness: 2,
                              color: Colors.black,
                              indent: 2,
                              endIndent: 2,
                            ),
                            Expanded(
                              child: Text(
                                "Prix TTC",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Spacer(),
                        VariableIndicator(
                          color: Colors.deepOrange,
                          icon: Icons.timelapse,
                          variableNotifier: hoursOfWorkNotifier,
                          textSize: 45,
                          height: 70,
                          width: 220,
                        ),
                        const Spacer(),
                        VariableIndicator(
                          color: Colors.green,
                          icon: Icons.euro,
                          variableNotifier: montantHTNotifier,
                          textSize: 45,
                          height: 70,
                          width: 220,
                        ),
                        const Spacer(),
                        VariableIndicator(
                          color: Colors.green,
                          icon: Icons.euro,
                          variableNotifier: totalHTNotifier,
                          textSize: 45,
                          height: 70,
                          width: 220,
                        ),
                        const Spacer(),
                        VariableIndicator(
                          color: Colors.green,
                          icon: Icons.euro,
                          variableNotifier: montantTTCNotifier,
                          textSize: 45,
                          height: 70,
                          width: 220,
                        ),
                        const Spacer(),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 560,
                      child: _buildContractDurationPicker(),
                    ),
                    const SizedBox(width: 24),
                    SizedBox(
                      width: 560,
                      child: _buildContractSignerPicker(),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                TextButton.icon(
                  onPressed: () => showPdfTemplateHelpDialog(context),
                  icon: const Icon(Icons.help_outline),
                  label: const Text('Aide du modèle PDF'),
                ),
                const SizedBox(height: 8),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    TravelButton(
                      color: Colors.deepPurple,
                      icon: Icons.navigate_before,
                      label: 'Précédent',
                      link: '/complement',
                      height: 100,
                      width: 500,
                      roundedBorder: 50,
                      textSize: 30,
                      scaleWidthFactor: 2,
                    ),
                    TravelButton(
                      color: Colors.green,
                      icon: Icons.picture_as_pdf,
                      label: 'Générer le PDF',
                      actionFunction: createPdfFromMarkdown,
                      height: 100,
                      width: 500,
                      roundedBorder: 50,
                      textSize: 30,
                      scaleWidthFactor: 2,
                      showSnackBar: true,
                      snackBarMessage: 'PDF généré avec succès',
                      errorSnackBarMessage:
                          'Le PDF n’a pas pu être généré. Le détail est affiché.',
                      onActionError: showPdfTemplateErrorDialog,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContractDurationPicker() {
    return SavedValuePicker(
      values: () => contractDurations,
      selectedValue: () => variablesContrat['dureeContrat']?.toString() ?? '',
      normalizeValue: normalizeContractDuration,
      onSelect: selectContractDuration,
      onAdd: addContractDuration,
      onRemove: removeContractDuration,
      onSetFavorite: setDefaultContractDuration,
      color: Colors.indigo,
      icon: Icons.event_repeat,
      itemIcon: Icons.event_note_outlined,
      title: 'Durée du contrat',
      emptySelectionText: 'Choisir une durée',
      emptyListText: 'Aucune durée enregistrée',
      favoriteLabel: 'Favori',
      favoriteTooltip: 'Définir comme durée favorite',
      currentFavoriteTooltip: 'Durée favorite actuelle',
      addLabel: 'Ajouter une durée',
      addDialogTitle: 'Ajouter une durée',
      inputLabel: 'Nouvelle durée',
      inputHint: '3 ans renouvelable par tacite reconduction',
      emptyInputError: 'La durée ne peut pas être vide.',
      duplicateInputError: 'Cette durée existe déjà dans le .contrapp.',
      addEmptySnackText: 'Durée vide : aucun ajout effectué',
      setFavoriteErrorText: 'Impossible de définir cette durée comme favorite',
      removeTitle: 'Suppression',
      removeQuestion: 'Supprimer cette durée ?',
      removeWarning:
          'Cette suppression la retirera du .contrapp pour les prochaines sessions.',
    );
  }

  Widget _buildContractSignerPicker() {
    return SavedValuePicker(
      values: () => contractSigners,
      selectedValue: () => variablesContrat['nomSignataire']?.toString() ?? '',
      normalizeValue: normalizeContractSigner,
      onSelect: selectContractSigner,
      onAdd: addContractSigner,
      onRemove: removeContractSigner,
      onSetFavorite: setDefaultContractSigner,
      color: Colors.teal,
      icon: Icons.draw,
      itemIcon: Icons.badge_outlined,
      title: 'Signataire',
      emptySelectionText: 'Choisir un signataire',
      emptyListText: 'Aucun signataire enregistré',
      favoriteLabel: 'Favori',
      favoriteTooltip: 'Définir comme signataire favori',
      currentFavoriteTooltip: 'Signataire favori actuel',
      addLabel: 'Ajouter un signataire',
      addDialogTitle: 'Ajouter un signataire',
      inputLabel: 'Nom du signataire',
      inputHint: 'Jean Dupont',
      emptyInputError: 'Le nom du signataire ne peut pas être vide.',
      duplicateInputError: 'Ce signataire existe déjà dans le .contrapp.',
      addEmptySnackText: 'Signataire vide : aucun ajout effectué',
      setFavoriteErrorText: 'Impossible de définir ce signataire comme favori',
      removeTitle: 'Suppression',
      removeQuestion: 'Supprimer ce signataire ?',
      removeWarning:
          'Cette suppression le retirera du .contrapp pour les prochaines sessions.',
    );
  }
}
