$ErrorActionPreference = 'Stop'

Write-Host 'Analyse statique Flutter...'
flutter analyze
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

# Plusieurs tests changent temporairement le dossier courant pour vérifier les
# chemins Windows. Une exécution séquentielle garantit leur isolation.
Write-Host 'Exécution de toute la suite de tests...'
flutter test --concurrency=1
exit $LASTEXITCODE
