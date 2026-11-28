# KLS – Ketty Life Simulator

2D Small dog life in Prague Žižkov.

8bitová plošinovka s bílou bišonkou Ketty na pražském Žižkově: Vítkov, minibos z toitoiky, bitva s Janem Žižkou, noční návrat, panička s nůžkami, útěk ze stříhání a park.

**Hrát / nainstalovat do mobilu:** https://ketty-life-simulator.netlify.app

## Struktura

| Cesta | Co to je |
|---|---|
| `src/hra.html` | zdrojový kód celé hry (jeden soubor: canvas, grafika, zvuky, levely) |
| `web/` | hotový web: úvodní stránka s instalací (`index.html`) a hra (`hra/index.html`) jako instalovatelná aplikace |
| `build.ps1` | z `src/hra.html` vyrobí `web/hra/index.html`, `web/version.json` a kopii `fluffynator.html` |
| `nasadit-web.ps1` | nahraje složku `web/` na Netlify (potřebuje `NETLIFY_AUTH_TOKEN` v proměnných prostředí) |

## Po každé změně hry

```powershell
.\build.ps1
.\nasadit-web.ps1
git add -A; git commit -m "popis změny"; git push
```

Nainstalovaná hra v telefonu si novou verzi načte sama (kontroluje `version.json`).
