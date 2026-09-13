import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const _templateExample =
    '''{{ marque_couverture | FROID &<br>CLIMATISATION | CONTRAT PRO }}
{{ titre_couverture | CONTRAT DE MAINTENANCE | N°SAV{{ numeroContrat }} }}
{{ tableau_offres }}
| Prestations | Offre 1 | Offre 2 | Offre 3 |
| --- | --- | --- | --- |
| **Portail client** | :non_inclus: | :inclus:<br>**Accès complet** | :vide:<br>Texte libre |
{{ /tableau_offres }}
{{ note_offres | * Note affichée en petit sous le tableau. }}
{{ conditions_offres | **Durée :** {{ dureeContrat }}. }}
{{ deux_cadres | Signature<br>**Ets PICQUETTE** | Signature<br>**CLIENT** }}''';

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
              const _HelpTitle('Tableau comparatif'),
              const Text(
                'Gardez exactement 4 colonnes et la ligne de séparation. '
                'Utilisez :inclus: pour la coche, :non_inclus: pour le point '
                'et :vide: pour ne dessiner aucun symbole. Le caractère | dans '
                'une cellule s’écrit \\|. Le tableau accepte jusqu’à 8 prestations.',
              ),
              const SizedBox(height: 16),
              const _HelpTitle('Exemple à copier'),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(dialogContext)
                      .colorScheme
                      .surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const SelectableText(
                  _templateExample,
                  style: TextStyle(fontFamily: 'monospace'),
                ),
              ),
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
