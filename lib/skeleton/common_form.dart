import 'package:contrapp/common_tiles/custom_form_field.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Importez le package intl
import 'package:contrapp/main.dart'; // Importez le fichier main.dart
import 'package:contrapp/common_tiles/super_title.dart'; // Importez le fichier super_title.dart
import 'package:contrapp/specific_tiles/saved_value_picker.dart';

class CommonForm extends StatefulWidget {
  const CommonForm({super.key});

  static CommonFormState? of(BuildContext context) =>
      context.findAncestorStateOfType<CommonFormState>();

  @override
  CommonFormState createState() => CommonFormState();
}

class CommonFormState extends State<CommonForm> {
  // Création des FocusNodes
  late FocusNode entrepriseFocusNode;

  @override
  void initState() {
    super.initState();

    // Initialisation des FocusNodes
    entrepriseFocusNode = FocusNode();

    // Demande le focus sur le premier champ du formulaire
    entrepriseFocusNode.requestFocus();
  }

  @override
  void dispose() {
    // Nettoyage des FocusNodes
    entrepriseFocusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 2),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(
                alpha: 0.8), // Increase opacity to make the shadow more visible
            spreadRadius: 10,
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: <Widget>[
            const SuperTitle(
                title: 'Informations sur l\'entreprise', color: Colors.purple),
            const SizedBox(height: 20),
            CustomFormField(
              color: Colors.purple,
              icon: Icons.business,
              textSize: 50,
              height: 100,
              label: "Nom de l'entreprise",
              initValue: variablesContrat['entreprise'],
              onChanged: (value) {
                variablesContrat['entreprise'] = value;
              },
              focusNode: entrepriseFocusNode,
            ),
            const SizedBox(
              height: 20,
            ),
            Row(
              children: <Widget>[
                Expanded(
                  child: CustomFormField(
                    color: Colors.blue,
                    icon: Icons.location_on,
                    textSize: 50,
                    height: 100,
                    label: "Adresse 1",
                    initValue: variablesContrat['adresse1'],
                    onChanged: (value) {
                      variablesContrat['adresse1'] = value;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CustomFormField(
                    color: Colors.blue,
                    icon: Icons.location_on,
                    textSize: 50,
                    height: 100,
                    label: "Adresse 2",
                    initValue: variablesContrat['adresse2'],
                    onChanged: (value) {
                      variablesContrat['adresse2'] = value;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: <Widget>[
                Expanded(
                  flex: 1, // Le widget orange occupe 1/3 de l'espace disponible
                  child: CustomFormField(
                    color: Colors.green,
                    icon: Icons.euro,
                    textSize: 50,
                    height: 100,
                    label: "Capital",
                    initValue: variablesContrat['capital'],
                    onChanged: (value) {
                      variablesContrat['capital'] = value;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2, // Le widget jaune occupe 2/3 de l'espace disponible
                  child: CustomFormField(
                    color: Colors.lightGreen,
                    icon: Icons.confirmation_num,
                    textSize: 50,
                    height: 100,
                    label: "Matricule",
                    initValue: variablesContrat['matricule'],
                    onChanged: (value) {
                      variablesContrat['matricule'] = value;
                    },
                  ),
                ),
              ],
            ),
            // const SizedBox(height: 20),
            const SizedBox(height: 20),
            const SuperTitle(
                title: 'Date et Version du Contrat', color: Colors.red),
            const SizedBox(height: 20),

            Row(
              children: <Widget>[
                Expanded(
                  flex:
                      2, // Le widget magenta occupe 1/2 de l'espace disponible
                  child: CustomFormField(
                    color: Colors.pink,
                    icon: Icons.description,
                    textSize: 40,
                    height: 90,
                    label: "Version",
                    initValue: variablesContrat['versionContrat'],
                    onChanged: (value) {
                      variablesContrat['versionContrat'] = value;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 4, // Le widget rouge occupe 1/2 de l'espace disponible
                  child: CustomFormField(
                    color: Colors.red,
                    icon: Icons.calendar_today,
                    textSize: 40,
                    height: 90,
                    label: "Date du contrat",
                    initValue: variablesContrat['date'],
                    onChanged: (value) {
                      variablesContrat['date'] = value;
                    },
                    onTap: onTapCalendar,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 9, // Le widget rouge occupe 1/2 de l'espace disponible
                  child: _buildContractorAddressPicker(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContractorAddressPicker() {
    return SavedValuePicker(
      values: () => contractorAddresses,
      selectedValue: () =>
          variablesContrat['adressePrestataire']?.toString() ?? '',
      normalizeValue: normalizeContractorAddress,
      onSelect: selectContractorAddress,
      onAdd: addContractorAddress,
      onRemove: removeContractorAddress,
      onSetFavorite: setDefaultContractorAddress,
      color: Colors.red,
      icon: Icons.store,
      itemIcon: Icons.location_on_outlined,
      title: 'Adresse utilisée',
      emptySelectionText: 'Choisir une adresse',
      emptyListText: 'Aucune adresse enregistrée',
      favoriteLabel: 'Par défaut',
      favoriteTooltip: 'Définir comme adresse par défaut',
      currentFavoriteTooltip: 'Adresse par défaut actuelle',
      addLabel: 'Ajouter une adresse',
      addDialogTitle: 'Ajouter une adresse',
      inputLabel: 'Nouvelle adresse',
      inputHint: 'Route de Sainte-Cecile | 84830 SERIGNAN',
      emptyInputError: 'L\'adresse ne peut pas etre vide.',
      duplicateInputError: 'Cette adresse existe deja dans le .contrapp.',
      addEmptySnackText: 'Adresse vide : aucun ajout effectue',
      setFavoriteErrorText:
          'Impossible de definir cette adresse comme valeur par defaut',
      removeTitle: 'Suppression',
      removeQuestion: 'Supprimer cette adresse ?',
      removeWarning:
          'Cette suppression est destructive et definitive. Elle sera retiree du .contrapp pour les prochaines sessions.',
      infoText:
          'Utilisez "$contractorAddressLineDelimiter" pour forcer un saut de ligne dans l\'en-tête du contrat.',
      removedValueDisplay: formatContractorAddressForContract,
      menuWidth: 520,
      entryHeight: 82,
      inputTextSize: 42,
    );
  }

  void onTapCalendar(TextEditingController controller) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: DateFormat('dd/MM/yyyy').parse(variablesContrat['date']),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (selectedDate != null) {
      setState(() {
        controller.text = DateFormat('dd/MM/yyyy').format(selectedDate);
      });
    }
  }
}
