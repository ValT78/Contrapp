import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const _templateExample =
    '''{{ marque_couverture | FROID &<br>CLIMATISATION | CONTRAT PRO }}
{{ titre_couverture | CONTRAT DE MAINTENANCE | N°SAV{{ numeroContrat }}<br>Date du contrat : {{ date }} }}
{{ deux_cadres | Entre<br>**Ets PICQUETTE**<br>{{ adressePrestataire }} | et<br>**{{ entreprise }}**<br>{{ adresse1 }}<br>{{ adresse2 }} }}
{{ equipements }}
{{ operations }}
{{ calendrier }}
{{ detail_prix }}
{{ annexe_texte }}
{{ pieces_jointes }}
{{ saut_de_page }}
{{ tableau_offres }}
| Prestations | Offre 1 | Offre 2 | Offre 3 |
| --- | --- | --- | --- |
| **Portail client** | :non_inclus: | :inclus:<br>**Accès complet** | :vide:<br>Texte libre |
{{ /tableau_offres }}
{{ note_offres | * Note affichée en petit sous le tableau. }}
{{ tarifs_offres | **Paiement mensuel**<br>12 mensualités | **Paiement annuel**<br>Paiement comptant | Essentiel | Priorité | Performance }}
{{ conditions_offres | **Durée :** {{ dureeContrat }}. }}
{{ signatures }}''';

const _templateVariables = '''{{ entreprise }} : nom du client
{{ adresse1 }} / {{ adresse2 }} : adresse du client
{{ adressePrestataire }} : adresse Picquette sur plusieurs lignes
{{ adressePrestataireInline }} : même adresse sur une ligne
{{ numeroContrat }} : numéro SAV du contrat
{{ date }} : date du contrat
{{ dureeContrat }} : durée sélectionnée
{{ nomSignataire }} : signataire Picquette sélectionné
{{ capital }} / {{ matricule }} : informations du client
{{ montantHT }} / {{ totalHT }} / {{ montantTTC }}
{{ customTva }} : taux de TVA''';

const _generatedCommands = '''{{ equipements }} : matériel sélectionné
{{ operations }} : opérations de maintenance
{{ calendrier }} : calendrier prévisionnel
{{ detail_prix }} : détail HT/TTC et compléments éventuels
{{ annexe_texte }} : remarques et annexes texte
{{ pieces_jointes }} : annexes images
{{ signatures }} : signatures, signataire et dates
{{ saut_de_page }} : nouvelle page''';

const _pricingExample =
    '''{{ tarifs_offres | paiement mensuel | paiement annuel | en-tête 1 | en-tête 2 | en-tête 3 }}''';

Future<void> showPdfTemplateHelpDialog(BuildContext context) async {
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.description_outlined),
          SizedBox(width: 12),
          Text('Aide du modèle PDF'),
        ],
      ),
      content: SizedBox(
        width: 720,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Le fichier template.md à la racine est le modèle modifiable. '
                'Les commandes restent seules sur leur ligne et leurs textes '
                'sont séparés par le caractère |.',
              ),
              const SizedBox(height: 16),
              const _HelpTitle('Mise en forme simple'),
              const Text(
                '<br> ajoute un retour à la ligne. Une ligne entourée de ** '
                'est affichée en plus gros et en gras dans les cadres et les '
                'tableaux. # crée un grand titre en bandeau gris. Les couleurs '
                'et les dimensions restent automatiques.',
              ),
              const SizedBox(height: 16),
              const _HelpTitle('Variables disponibles'),
              const _HelpCodeBlock(_templateVariables),
              const SizedBox(height: 16),
              const _HelpTitle('Contenu généré par l’application'),
              const Text(
                'Chaque commande peut être déplacée dans le modèle. detail_prix '
                'reste toujours visible, même sans complément. Les autres sections '
                'vides sont automatiquement masquées lorsque cela s’applique.',
              ),
              const SizedBox(height: 8),
              const _HelpCodeBlock(_generatedCommands),
              const SizedBox(height: 16),
              const _HelpTitle('Tableau comparatif'),
              const Text(
                'Gardez exactement 4 colonnes et la ligne de séparation. '
                'Utilisez :inclus: pour la coche, :non_inclus: pour le point '
                'et :vide: pour ne dessiner aucun symbole. Le caractère | dans '
                'une cellule s’écrit \\|. Le tableau accepte jusqu’à 8 prestations.',
              ),
              const SizedBox(height: 16),
              const _HelpTitle('Tarifs et signatures'),
              const Text(
                'tarifs_offres accepte les deux libellés de paiement, puis '
                'facultativement les trois en-têtes des offres. Sans ces trois '
                'en-têtes, les noms configurés dans l’application sont utilisés.',
              ),
              const SizedBox(height: 8),
              const _HelpCodeBlock(_pricingExample),
              const SizedBox(height: 8),
              const Text(
                'La commande {{ signatures }} ajoute automatiquement le nom du '
                'signataire sélectionné, la date du contrat et l’image de signature '
                'Picquette. La date du client reste vide.',
              ),
              const SizedBox(height: 16),
              const _HelpTitle('Couverture et mise en page'),
              const Text(
                'marque_couverture et titre_couverture attendent deux textes. '
                'deux_cadres attend deux contenus. ligne affiche deux textes sur '
                'une ligne et separateur dessine un trait horizontal.',
              ),
              const SizedBox(height: 16),
              const _HelpTitle('Exemple à copier'),
              const _HelpCodeBlock(_templateExample),
              const SizedBox(height: 12),
              const Text(
                'Les anciennes commandes {{ couverture }} et '
                '{{ offre_finale }} restent compatibles. La documentation '
                'complète se trouve dans MODELE_PDF.md.',
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton.icon(
          onPressed: () async {
            await Clipboard.setData(
              const ClipboardData(text: _templateExample),
            );
          },
          icon: const Icon(Icons.copy),
          label: const Text('Copier l’exemple'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Fermer'),
        ),
      ],
    ),
  );
}

class _HelpTitle extends StatelessWidget {
  const _HelpTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}

class _HelpCodeBlock extends StatelessWidget {
  const _HelpCodeBlock(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: SelectableText(
        text,
        style: const TextStyle(fontFamily: 'monospace'),
      ),
    );
  }
}
