# Instrukcja konfiguracji GitHub Projects i uzupełnienia zrzutów ekranu

Poniższe kroki pozwalają w ok. 5 minut zaimportować cały Product Backlog (`PB-01`–`PB-17`) i Backlog Sprintu 1 (`T-01`–`T-25` + kryteria akceptacji) do repozytorium `elprofesoriqo/rpi`, skonfigurować widoki w **GitHub Projects** oraz podmienić ramki zastępcze w raporcie na prawdziwe zrzuty ekranu.

## 1. Import zgłoszeń do GitHub Issues

1. Zainstaluj GitHub CLI (`winget install --id GitHub.cli`) i zaloguj się:
   ```powershell
   gh auth login
   ```
2. Najpierw uruchom podgląd bez wysyłania danych:
   ```powershell
   .\scripts\import-github-backlog.ps1 -DryRun
   ```
3. Następnie wykonaj właściwy import:
   ```powershell
   .\scripts\import-github-backlog.ps1 -Repo "elprofesoriqo/rpi"
   ```
   Skrypt automatycznie utworzy etykiety (`type:*`, `priority:*`, `sprint-*`, `sp:*`), kamień milowy `Sprint 1 (30.11-13.12.2026)` oraz wszystkie 17 zgłoszeń (`[PB-01]`–`[PB-17]`) wraz z zadaniami wytwórczymi i listami kontrolnymi kryteriów akceptacji.

*(Alternatywnie dane wszystkich 17 elementów znajdują się w pliku `docs/backlog-import-github.csv`.)*

## 2. Konfiguracja projektu w GitHub Projects

1. W repozytorium `elprofesoriqo/rpi` przejdź do zakładki **Projects → New project → Team planning** i nazwij projekt np. `RankIt – Scrum Backlog`.
2. Dodaj do projektu wszystkie 17 zgłoszeń z repozytorium (**+ Add item → Add item from repository**).
3. Skonfiguruj pola własne projektu (**Settings → Custom fields**):
   - `Status` (Single select): `Backlog`, `To Do`, `In Progress`, `In Review`, `Done`
   - `Priority` (Single select): `Must (P1)`, `Should (P2)`, `Could (P3)`, `Won't (P4)`
   - `Story Points` (Number)
   - `Business Value` (Number)
   - `Estimate (h)` (Number)
   - `Iteration` (Iteration, 2 tygodnie): `Sprint 1` (`2026-11-30` – `2026-12-13`), `Sprint 2`, `Sprint 3`
4. Utwórz 3 widoki wymagane na demonstrację na zajęciach:
   - **Product Backlog** (Table): kolumny `Title`, `Labels`, `Priority`, `Business Value`, `Story Points`, `Iteration`; posortowany od `PB-01` do `PB-17`.
   - **Sprint 1 Backlog** (Table): filtr `milestone:"Sprint 1 (30.11-13.12.2026)"` lub `iteration:"Sprint 1"`.
   - **Sprint 1 Board** (Board / Kanban): kolumny `To Do`, `In Progress`, `In Review`, `Done`, filtr `iteration:"Sprint 1"`.

## 3. Jakie zrzuty ekranu wykonać i gdzie je zapisać

Zapisz 4 zrzuty ekranu w katalogu `docs/assets/`:

| Plik docelowy | Zawartość zrzutu ekranu | Sekcja w raporcie |
|---|---|---|
| `docs/assets/github-product-backlog.png` | Widok tabelaryczny `Product Backlog` (`PB-01`–`PB-17` z priorytetami i SP) | Sekcja 4 |
| `docs/assets/github-sprint-backlog.png` | Widok `Sprint 1 Backlog` (`PB-01`–`PB-07`, przypisane osoby, godziny) | Sekcja 7 |
| `docs/assets/github-kanban-board.png` | Tablica Kanban `Sprint 1 Board` z kolumnami i aktualnym stanem kart | Sekcja 7 |
| `docs/assets/github-acceptance-criteria.png` | Otwarte zgłoszenie Issue (np. `[PB-01]` / `[PB-03]`) z widocznymi kryteriami akceptacji | Sekcja 8 |

## 4. Podmiana ramek zastępczych w LaTeX i ponowna kompilacja

W pliku `docs/latex/backlog-produktu-i-sprintu.tex` zamień wywołania `\ScreenshotPlaceholder{...}{...}{nazwa.png}` na standardowe:

```latex
\begin{figure}[htbp]
  \centering
  \includegraphics[width=\textwidth]{../assets/github-product-backlog.png}
  \caption{Widok Product Backlog w GitHub Projects.}
\end{figure}
```

Następnie skompiluj dwukrotnie w MiKTeX / Overleaf:
```powershell
cd docs/latex
pdflatex -output-directory=../output/pdf backlog-produktu-i-sprintu.tex
pdflatex -output-directory=../output/pdf backlog-produktu-i-sprintu.tex
```
