# Tests de non-régression métier

Toute la logique de test du projet reste dans ce dossier. La suite couvre
notamment les calculs tarifaires, les valeurs numériques, le calendrier, la
sérialisation, la compatibilité des anciens `.cntrt`, les modèles, les widgets
critiques et la génération PDF.

## Tout lancer

Depuis la racine du projet :

```powershell
.\test\run_all_tests.ps1
```

Cette commande exécute `flutter analyze`, puis tous les tests séquentiellement.
L'exécution séquentielle isole les tests de chemins qui changent temporairement
le dossier courant.

## Règles métier verrouillées

- Les montants affichés sont arrondis à l'euro le plus proche.
- Les saisies numériques sont positives ou nulles ; les décimales utilisent
  aussi bien la virgule que le point et ne sont affichées que si nécessaire.
- La mensualisation de l'option 1 applique son coefficient au tarif de base ;
  les options 2 et 3 appliquent leur coefficient par rapport à l'option 1.
- Les options sont saisies et calculées en HT ; leur montant TTC est dérivé
  du taux de TVA du contrat.
- Le nombre de visites attendu d'un équipement est le maximum de ses machines.
- Les champs métier peuvent rester vides et les noms en double sont autorisés.
- Les anciennes données d'astreinte sont tolérées au chargement, ignorées puis
  retirées avant le prochain enregistrement.
