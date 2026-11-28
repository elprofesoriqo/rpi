# RankIt

RankIt to aplikacja webowa do tworzenia rankingów i oceniania różnych rzeczy. Materiały przygotowano na przedmiot Realizacja Projektu Informatycznego 2026/2027.

## Zespół

- Igor Jankowski
- Piotr Ratkowski
- Zachariasz Słupski
- Tymon Jezionek

## Jeden plik do wysłania

- Do wysłania: [pakiet PDF](docs/output/pdf/pakiet-do-oddania.pdf).
- Pakiet zawiera raport, prezentację repozytorium i szablonu oraz gotowy szablon dokumentu.

Źródła LaTeX: [raport](docs/latex/organizacja-i-infrastruktura.tex), [prezentacja](docs/latex/prezentacja-repozytorium-i-szablonu.tex), [szablon](docs/latex/szablon-dokumentu-projektu.tex) i [źródło pakietu](docs/latex/pakiet-do-oddania.tex).

Wspólny styl LaTeX jest w [`docs/latex/rankit.sty`](docs/latex/rankit.sty). Zrzut składu zespołu RankIt w Messengerze użyty w raporcie znajduje się w [`docs/assets/rankit-team-messenger.png`](docs/assets/rankit-team-messenger.png).

## Etap 3 – Scrum: Backlog produktu i backlog sprintu

- Raport PDF: [Scrum: Backlog produktu i backlog sprintu](docs/output/pdf/backlog-produktu-i-sprintu.pdf) (`RPI-RANKIT-SCR-001`).
- Źródło LaTeX: [backlog-produktu-i-sprintu.tex](docs/latex/backlog-produktu-i-sprintu.tex).
- Import do GitHub Issues / Projects: skrypt [`scripts/import-github-backlog.ps1`](scripts/import-github-backlog.ps1), dane CSV [`docs/backlog-import-github.csv`](docs/backlog-import-github.csv) oraz instrukcja [`docs/INSTRUKCJA-GITHUB-PROJECTS.md`](docs/INSTRUKCJA-GITHUB-PROJECTS.md).

## Repozytorium

Git i GitHub przechowują źródła LaTeX, dokumenty PDF i historię zmian. Kod aplikacji oraz jej stos technologiczny nie zostały jeszcze dodane.

## Pliki PDF

PDF-y zostały skompilowane ze źródeł LaTeX w MiKTeX i znajdują się w `docs/output/pdf/`. Raport i prezentację kompiluje się dwukrotnie, aby odświeżyć spis treści i numerację slajdów. Pakiet PDF łączy raport, prezentację i szablon w jeden plik do przesłania.
