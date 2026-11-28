# Nahraje složku web na Netlify (Ketty Life Simulator).
# Potřebuje přístupový token v proměnné prostředí NETLIFY_AUTH_TOKEN (nastavíš ho jednou sám, viz návod).
# Při prvním spuštění založí web a jeho ID uloží do netlify-site.txt, potom už jen nahrává nové verze.
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
$web = Join-Path $here 'web'
$idFile = Join-Path $here 'netlify-site.txt'
$token = [Environment]::GetEnvironmentVariable('NETLIFY_AUTH_TOKEN', 'User')
if (-not $token) { $token = $env:NETLIFY_AUTH_TOKEN }
if (-not $token) { Write-Host 'Chybí NETLIFY_AUTH_TOKEN – nejdřív nastav token podle návodu.'; exit 1 }
$h = @{ Authorization = "Bearer $token"; 'User-Agent' = 'keety-deploy' }
$api = 'https://api.netlify.com/api/v1'

if (Test-Path $idFile) { $siteId = (Get-Content $idFile -Raw).Trim() }
else {
  $name = if ($args.Count -gt 0) { $args[0] } else { 'ketty-life-simulator' }
  try { $site = Invoke-RestMethod -Method Post -Uri "$api/sites" -Headers $h -ContentType 'application/json' -Body (@{ name = $name } | ConvertTo-Json) }
  catch { Write-Host "Název '$name' je asi obsazený, zkouším $name-$(Get-Random -Maximum 9999)"; $site = Invoke-RestMethod -Method Post -Uri "$api/sites" -Headers $h -ContentType 'application/json' -Body (@{ name = "$name-$(Get-Random -Maximum 9999)" } | ConvertTo-Json) }
  $siteId = $site.id; Set-Content -Path $idFile -Value $siteId -Encoding ascii
  Write-Host "Založen web: $($site.ssl_url)"
}

$zip = Join-Path $env:TEMP 'keety-web.zip'
if (Test-Path $zip) { Remove-Item $zip -Force }
Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.IO.Compression
# zip entries must use forward slashes (hra/index.html), otherwise Netlify sees a file named "hra\index.html"
$fs = [IO.File]::Open($zip, 'Create'); $za = New-Object IO.Compression.ZipArchive($fs, [IO.Compression.ZipArchiveMode]::Create)
Get-ChildItem $web -Recurse -File | ForEach-Object {
  $rel = $_.FullName.Substring($web.Length + 1).Replace('\', '/')
  [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($za, $_.FullName, $rel) | Out-Null }
$za.Dispose(); $fs.Dispose()
$d = Invoke-RestMethod -Method Post -Uri "$api/sites/$siteId/deploys" -Headers $h -ContentType 'application/zip' -InFile $zip
for ($i = 0; $i -lt 30 -and $d.state -notin 'ready', 'error'; $i++) { Start-Sleep 2; $d = Invoke-RestMethod -Uri "$api/deploys/$($d.id)" -Headers $h }
Remove-Item $zip -Force
Write-Host "Stav: $($d.state)"
Write-Host "Adresa: $($d.ssl_url)"
