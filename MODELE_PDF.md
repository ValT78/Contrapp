# Personnaliser le modèle PDF

L'application lit en priorité le fichier `template.md` placé à sa racine. Le fichier `assets/template.md` sert de modèle de secours intégré à l'application.

## Règles générales

- Une commande `{{ ... }}` doit être écrite seule sur sa ligne.
- Les paramètres d'une commande sont séparés par `|`.
- `<br>` ajoute un retour à la ligne dans un cadre ou une cellule.
- `**une ligne**` affiche cette ligne en plus gros et en gras dans les cadres et les cellules structurées.
- Les variables comme `{{ entreprise }}` et `{{ numeroContrat }}` sont remplacées par les données du contrat.
- `{{ saut_de_page }}` commence une nouvelle page.
- `# Grand titre` crée le bandeau gris Picquette ; `## Sous-titre` crée un titre centré sans bandeau.

Les couleurs, tailles, marges, logos, tableaux, cases et symboles restent définis par l'application afin de conserver le visuel Picquette.

## Couverture

```text
{{ marque_couverture | FROID &<br>CLIMATISATION | CONTRAT PRO }}
{{ titre_couverture | CONTRAT DE MAINTENANCE | N°SAV{{ numeroContrat }}<br>Date du contrat : {{ date }} }}
{{ deux_cadres | Entre<br>**Ets PICQUETTE**<br>**{{ adressePrestataire }}**<br><br>ci-après désigné : Ets PICQUETTE | et<br>**{{ entreprise }}**<br>**{{ adresse1 }}**<br>**{{ adresse2 }}**<br>ci-après désigné : le client }}
```

`deux_cadres` attend exactement deux contenus et présente deux informations côte à côte.

## Tableau comparatif

```text
{{ tableau_offres }}
| Prestations | Picquette Essentiel | Picquette Priorité | Picquette Performance |
| --- | --- | --- | --- |
| **Portail client** | :non_inclus: | :inclus:<br>**Accès complet** | :inclus:<br>**Accès complet** |
{{ /tableau_offres }}
```

Le tableau doit contenir exactement quatre colonnes : une colonne de prestation et trois colonnes d'offres. Sa deuxième ligne doit rester `| --- | --- | --- | --- |`. Huit prestations au maximum sont acceptées pour préserver la dernière page.

Les marqueurs disponibles sont :

- `:inclus:` : coche graphique violette ;
- `:non_inclus:` : point graphique ;
- `:vide:` : aucun symbole, avec éventuellement du texte après `<br>`.

Les caractères `✓` et `•` sont aussi reconnus en début de cellule pour faciliter le copier-coller, mais les marqueurs écrits en toutes lettres sont recommandés.

Pour écrire un caractère `|` à l'intérieur d'une cellule, utilisez `\|`.

## Tarifs et signatures

```text
{{ tarifs_offres | **Paiement Mensuel**<br>12 mensualités<br>Facturation mensuelle | **Paiement Annuel**<br>Paiement comptant à la<br>signature du contrat | Essentiel | Priorité | Performance }}

**Durée du contrat :** {{ dureeContrat }}. **Périodicité :** Suivre le calendrier prévisionnel des visites.

{{ signatures }}
```

Les deux premiers paramètres modifient les libellés des lignes de paiement. Les trois suivants modifient les en-têtes des offres. Pour conserver les noms configurés dans l'application, l'ancienne forme à deux paramètres reste acceptée. Les montants, la TVA et les calculs restent fournis par l'application.

`signatures` ajoute le signataire sélectionné, la date du contrat et l'image de signature dans le cadre du prestataire. Le cadre du client affiche un champ `Date :` laissé vide.

Pour conserver les petites tailles du visuel final, utilisez `{{ note_offres | texte }}` sous le tableau comparatif et `{{ conditions_offres | texte }}` sous les tarifs. Ces deux textes acceptent les variables, `<br>` et `**texte en gras**`.

## Compatibilité

Les anciennes commandes `{{ couverture }}` et `{{ offre_finale }}` restent valides. Elles reproduisent les blocs complets historiques, mais leur texte interne n'est pas personnalisable. Utilisez les commandes détaillées ci-dessus pour un nouveau modèle.

## Variables courantes

- `{{ entreprise }}`
- `{{ adresse1 }}` et `{{ adresse2 }}`
- `{{ adressePrestataire }}`
- `{{ numeroContrat }}`
- `{{ date }}`
- `{{ dureeContrat }}`
- `{{ nomSignataire }}`
- `{{ montantHT }}`, `{{ totalHT }}`, `{{ customTva }}` et `{{ montantTTC }}`

## Contenu généré par l'application

- `{{ equipements }}` : tableau du matériel sélectionné ;
- `{{ operations }}` : opérations de maintenance ;
- `{{ calendrier }}` : calendrier prévisionnel ;
- `{{ annexe_texte }}` : remarques de l'annexe ;
- `{{ pieces_jointes }}` : images jointes ;
- `{{ detail_prix }}` : détail permanent du prix HT/TTC et compléments éventuels, à placer en haut de la page finale ;
- `{{ signatures }}` : cadres de signature du prestataire et du client ;
- `{{ saut_de_page }}` : nouvelle page.

Ces commandes peuvent être déplacées librement dans le modèle. `{{ ligne | gauche | droite }}`, `{{ deux_cadres | gauche | droite }}` et `{{ separateur }}` permettent aussi de composer une mise en page simple.

L'ancienne commande `{{ tarifs_complement }}` reste acceptée pour les modèles existants et produit le même détail du prix.
