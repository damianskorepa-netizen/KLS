# Sestaví hru a nahraje ji na GitHub. GitHub Pages pak web sám přestaví (asi za minutu)
# na https://damianskorepa-netizen.github.io/KLS/ a telefony si novou verzi načtou samy.
# Použití:  .\nasadit.ps1 "popis změny"
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$msg = if ($args.Count -gt 0) { $args[0] } else { 'Aktualizace hry' }
& (Join-Path $PSScriptRoot 'build.ps1')
git add -A
git commit -q -m $msg
git push -q
Write-Host "Nahráno. Web: https://damianskorepa-netizen.github.io/KLS/"
