# KLS – Ketty Life Simulator

2D Small dog life in Prague Žižkov.

8bitová plošinovka s bílou bišonkou Ketty na pražském Žižkově: Vítkov, minibos z toitoiky, bitva s Janem Žižkou, noční návrat, panička s nůžkami, útěk ze stříhání a park.

**Hrát / nainstalovat do mobilu:** https://damianskorepa-netizen.github.io/KLS/

## Struktura

| Cesta | Co to je |
|---|---|
| `src/hra.html` | zdrojový kód celé hry (jeden soubor: canvas, grafika, zvuky, levely) |
| `web/` | hotový web: úvodní stránka s instalací (`index.html`) a hra (`hra/index.html`) jako instalovatelná aplikace |
| `build.ps1` | z `src/hra.html` vyrobí `web/hra/index.html`, `web/version.json` a kopii `fluffynator.html` |
| `nasadit.ps1` | sestaví hru, uloží změny do gitu a nahraje je na GitHub |
| `.github/workflows/pages.yml` | po každém nahrání zveřejní složku `web/` na GitHub Pages |

## Po každé změně hry

```powershell
.\nasadit.ps1 "popis změny"
```

GitHub Pages web přestaví asi za minutu. Nainstalovaná hra v telefonu si novou verzi načte sama (kontroluje `version.json`).
