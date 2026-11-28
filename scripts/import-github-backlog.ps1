<#
.SYNOPSIS
    Importuje Product Backlog (PB-01..PB-17) oraz Sprint 1 Backlog (zadania i kryteria akceptacji)
    projektu RankIt do GitHub Issues za pomocą GitHub CLI (gh).

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\scripts\import-github-backlog.ps1 -DryRun
    powershell -ExecutionPolicy Bypass -File .\scripts\import-github-backlog.ps1 -Repo "elprofesoriqo/rpi"
#>
param(
    [string]$Repo = "elprofesoriqo/rpi",
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
$OutputEncoding = [System.Text.UTF8Encoding]::new($false)

if (-not $DryRun) {
    if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
        Write-Error "Nie znaleziono GitHub CLI (gh). Zainstaluj z https://cli.github.com/ i uruchom 'gh auth login'."
    }
    gh auth status | Out-Null
}

Write-Host "=== Konfiguracja etykiet dla repozytorium: $Repo ===" -ForegroundColor Cyan

$labels = @(
    @{ name = "type:functional";     color = "243B53"; desc = "Wymaganie funkcjonalne (User Story)" },
    @{ name = "type:non-functional"; color = "2CB1BC"; desc = "Wymaganie pozafunkcjonalne (NF)" },
    @{ name = "priority:must";       color = "B60205"; desc = "MoSCoW: Must Have (P1)" },
    @{ name = "priority:should";     color = "D93F0B"; desc = "MoSCoW: Should Have (P2)" },
    @{ name = "priority:could";      color = "FBCA04"; desc = "MoSCoW: Could Have (P3)" },
    @{ name = "priority:wont";       color = "C5DEF5"; desc = "MoSCoW: Won't Have w MVP (P4)" },
    @{ name = "sprint-1";            color = "0E8A16"; desc = "Zakres Sprintu 1 (30.11.2026 - 13.12.2026)" },
    @{ name = "sprint-2";            color = "1D76DB"; desc = "Planowane na Sprint 2" },
    @{ name = "sprint-3";            color = "5319E7"; desc = "Planowane na Sprint 3" },
    @{ name = "sp:2";                color = "EDEDED"; desc = "Rozmiar: 2 Story Points" },
    @{ name = "sp:3";                color = "EDEDED"; desc = "Rozmiar: 3 Story Points" },
    @{ name = "sp:5";                color = "EDEDED"; desc = "Rozmiar: 5 Story Points" },
    @{ name = "sp:8";                color = "EDEDED"; desc = "Rozmiar: 8 Story Points" }
)

foreach ($l in $labels) {
    if ($DryRun) {
        Write-Host "[DRY-RUN] gh label create $($l.name) --repo $Repo --color $($l.color) --force"
    } else {
        gh label create $l.name --repo $Repo --color $l.color --description $l.desc --force | Out-Null
    }
}

Write-Host "=== Tworzenie Milestone: Sprint 1 (30.11-13.12.2026) ===" -ForegroundColor Cyan
$milestoneTitle = "Sprint 1 (30.11-13.12.2026)"
$milestoneDesc = "Cel Sprintu 1: Działający, zwalidowany i responsywny rdzeń RankIt (PB-01..PB-07, 26 SP, 56 h)."
if ($DryRun) {
    Write-Host "[DRY-RUN] Create milestone '$milestoneTitle' due 2026-12-13T23:59:59Z"
} else {
    $existingMs = gh api "repos/$Repo/milestones" --jq ".[] | select(.title == `"$milestoneTitle`") | .number"
    if (-not $existingMs) {
        gh api "repos/$Repo/milestones" -f "title=$milestoneTitle" -f "due_on=2026-12-13T23:59:59Z" -f "description=$milestoneDesc" | Out-Null
    }
}

$issues = @(
    @{
        id = "PB-01"
        title = "[PB-01] Tworzenie nowego rankingu"
        labels = "type:functional,priority:must,sprint-1,sp:5"
        sprint1 = $true
        body = @'
### User Story
Jako twórca rankingu chcę utworzyć nowy ranking (tytuł, opis, wybór skali ocen 1-5 lub 1-10), aby zebrać propozycje grupy w jednym miejscu.

**Metryka PBI:** Priorytet: Must (P1) | Wartość biznesowa: 100 | Rozmiar: 5 SP | Plan: Sprint 1

### Zadania wytwórcze (12 h)
- [ ] **T-01** (3 h, Igor Jankowski): Inicjalizacja szkieletu aplikacji (struktura frontend/backend, konfiguracja DB i skryptu uruchomieniowego).
- [ ] **T-02** (2 h, Zachariasz Słupski): Zaprojektowanie modelu danych `Ranking` (id, slug, tytuł, opis, skala ocen, data utworzenia) i migracji DB.
- [ ] **T-03** (2 h, Zachariasz Słupski): Implementacja endpointów API `POST /api/rankings` oraz `GET /api/rankings/:slug`.
- [ ] **T-04** (3 h, Piotr Ratkowski): Projekt i implementacja widoku oraz formularza tworzenia rankingu (wybór skali 1-5 lub 1-10).
- [ ] **T-05** (2 h, Tymon Jezionek): Testy jednostkowe i akceptacyjne ścieżki tworzenia rankingu.

### Kryteria akceptacji (Acceptance Criteria)
- [ ] **AC-01.1:** Mając otwarty formularz nowego rankingu, kiedy użytkownik wpisze tytuł (3-100 znaków), opcjonalny opis (do 500 znaków), wybierze skalę 1-5 lub 1-10 i zatwierdzi formularz, wtedy ranking zostaje zapisany w bazie danych, a użytkownik przekierowany na unikalną stronę utworzonego rankingu.
- [ ] **AC-01.2:** Mając pusty tytuł lub tytuł krótszy niż 3 znaki, kiedy użytkownik spróbuje utworzyć ranking, wtedy formularz blokuje zapis i wyświetla czytelny komunikat błędu przy polu tytułu.
- [ ] **AC-01.3:** Mając utworzony ranking, kiedy użytkownik odświeży stronę w przeglądarce, wtedy tytuł, opis i wybrana skala ocen są wczytywane trwale z bazy danych.
'@
    },
    @{
        id = "PB-02"
        title = "[PB-02] Dodawanie i wyświetlanie pozycji w rankingu"
        labels = "type:functional,priority:must,sprint-1,sp:5"
        sprint1 = $true
        body = @'
### User Story
Jako twórca rankingu chcę dodawać oceniane pozycje (nazwa, opis, opcjonalny URL) i widzieć ich listę, aby uczestnicy wiedzieli, co podlega ocenie.

**Metryka PBI:** Priorytet: Must (P1) | Wartość biznesowa: 95 | Rozmiar: 5 SP | Plan: Sprint 1

### Zadania wytwórcze (9 h)
- [ ] **T-06** (2 h, Zachariasz Słupski): Rozszerzenie modelu danych o encję `RankingItem` (relacja z `Ranking`, nazwa, opis, opcjonalny URL).
- [ ] **T-07** (2 h, Zachariasz Słupski): Implementacja endpointów API `POST` i `GET /api/rankings/:slug/items`.
- [ ] **T-08** (3 h, Piotr Ratkowski): Implementacja widoku listy pozycji oraz formularza dodawania nowej pozycji na stronie rankingu.
- [ ] **T-09** (2 h, Tymon Jezionek): Scenariusze testowe dodawania i wyświetlania pozycji (w tym pusty ranking i opcjonalny link).

### Kryteria akceptacji (Acceptance Criteria)
- [ ] **AC-02.1:** Mając otwarty istniejący ranking, kiedy użytkownik doda pozycję z nazwą (2-100 znaków), opcjonalnym opisem (do 300 znaków) i opcjonalnym poprawnym adresem URL (`http://` lub `https://`), wtedy pozycja pojawia się na liście bez konieczności ręcznego przeładowania strony.
- [ ] **AC-02.2:** Mając nowy ranking bez żadnych pozycji, kiedy użytkownik otworzy jego stronę, wtedy wyświetlany jest przyjazny komunikat zachęcający do dodania pierwszej propozycji.
- [ ] **AC-02.3:** Mając pozycję z uzupełnionym polem URL, kiedy użytkownik kliknie link przy pozycji, wtedy strona zewnętrzna otwiera się w nowej karcie z atrybutami bezpieczeństwa `noopener noreferrer`.
'@
    },
    @{
        id = "PB-03"
        title = "[PB-03] Wystawianie ocen pozycjom w rankingu"
        labels = "type:functional,priority:must,sprint-1,sp:5"
        sprint1 = $true
        body = @'
### User Story
Jako oceniający chcę przyznać ocenę wybranym pozycjom w skali ustalonej przez twórcę, aby wyrazić swoją preferencję.

**Metryka PBI:** Priorytet: Must (P1) | Wartość biznesowa: 95 | Rozmiar: 5 SP | Plan: Sprint 1

### Zadania wytwórcze (10 h)
- [ ] **T-10** (2 h, Zachariasz Słupski): Model danych `Vote` (wartość oceny, identyfikator sesji głosującego, timestamp) i zapis w DB.
- [ ] **T-11** (3 h, Zachariasz Słupski): Endpoint API `POST /api/items/:id/votes` z obsługą identyfikatora sesji przeglądarkowej.
- [ ] **T-12** (3 h, Piotr Ratkowski): Interaktywny komponent oceniania (1-5 gwiazdek / 1-10 punktów) z potwierdzeniem zapisu.
- [ ] **T-13** (2 h, Tymon Jezionek): Testy wystawiania ocen dla obu skal i weryfikacja komunikatów zwrotnych.

### Kryteria akceptacji (Acceptance Criteria)
- [ ] **AC-03.1:** Mając ranking ze skalą 1-5 (lub 1-10), kiedy oceniający wybierze wartość mieszczącą się w skali i zatwierdzi głos, wtedy ocena zostaje zapisana w bazie danych, a interfejs wyświetla potwierdzenie zapisu.
- [ ] **AC-03.2:** Mając oddany głos dla danej pozycji w bieżącej sesji przeglądarkowej, kiedy użytkownik spróbuje ponownie zagłosować na tę samą pozycję z tej samej sesji, wtedy system informuje o oddanym już głosie i nie dopisuje duplikatu w bazie.
- [ ] **AC-03.3:** Mając próbę wysłania przez API oceny spoza dozwolonej skali (np. 0, 6 w skali 1-5 lub wartość niecałkowita), wtedy backend zwraca kod błędu `400 Bad Request` i odrzuca zapis.
'@
    },
    @{
        id = "PB-04"
        title = "[PB-04] Automatyczne obliczanie średniej i sortowanie wyników"
        labels = "type:functional,priority:must,sprint-1,sp:3"
        sprint1 = $true
        body = @'
### User Story
Jako odbiorca wyników chcę widzieć automatycznie wyliczoną średnią ocen, liczbę głosów oraz pozycje posortowane malejąco (z czytelną regułą rozstrzygania remisów), aby szybko wyłonić zwycięzcę.

**Metryka PBI:** Priorytet: Must (P1) | Wartość biznesowa: 90 | Rozmiar: 3 SP | Plan: Sprint 1

### Zadania wytwórcze (8 h)
- [ ] **T-14** (2 h, Zachariasz Słupski): Logika obliczania średniej (zaokrąglenie do 2 miejsc), zliczania głosów i reguły rozstrzygania remisów.
- [ ] **T-15** (2 h, Piotr Ratkowski): Komponent uporządkowanej tabeli wyników (miejsce, średnia, liczba głosów) na widoku rankingu.
- [ ] **T-16** (2 h, Igor Jankowski): Integracja frontend-backend, obsługa stanów ładowania i błędów przy odświeżaniu wyników.
- [ ] **T-17** (2 h, Tymon Jezionek): Testy jednostkowe agregacji wyników (0 głosów, ułamkowe średnie, remisy, kolejność).

### Kryteria akceptacji (Acceptance Criteria)
- [ ] **AC-04.1:** Mając pozycję z oddanymi głosami (np. 5, 4, 5), kiedy wyświetlana jest tabela wyników, wtedy widoczna jest średnia arytmetyczna zaokrąglona do 2 miejsc po przecinku (`4,67`) oraz dokładna liczba głosów (`3`).
- [ ] **AC-04.2:** Mając kilka ocenionych pozycji, kiedy pojawi się nowa ocena, wtedy ranking automatycznie przelicza kolejność malejąco według średniej; w przypadku remisu średniej wyżej znajduje się pozycja z większą liczbą głosów, a następnie według kolejności alfabetycznej nazwy.
- [ ] **AC-04.3:** Mając pozycję bez żadnej oceny (0 głosów), kiedy wyświetlana jest tabela wyników, wtedy pozycja pokazuje etykietę "Brak ocen" zamiast `NaN`/`0,00` i jest wyświetlana na końcu rankingu.
'@
    },
    @{
        id = "PB-05"
        title = "[PB-05] Udostępnianie rankingu unikalnym linkiem"
        labels = "type:functional,priority:must,sprint-1,sp:2"
        sprint1 = $true
        body = @'
### User Story
Jako twórca rankingu chcę skopiować krótki, unikalny link do rankingu, aby łatwo zaprosić znajomych do głosowania przez czat.

**Metryka PBI:** Priorytet: Must (P1) | Wartość biznesowa: 85 | Rozmiar: 2 SP | Plan: Sprint 1

### Zadania wytwórcze (5 h)
- [ ] **T-18** (2 h, Igor Jankowski): Generowanie krótkiego, niezgadywalnego `slug` URL oraz konfiguracja routingu strony rankingu.
- [ ] **T-19** (2 h, Igor Jankowski): Przycisk "Kopiuj link" (Clipboard API + powiadomienie) oraz obsługa widoku 404 dla błędnego adresu.
- [ ] **T-20** (1 h, Tymon Jezionek): Testy otwierania linku w osobnej sesji/przeglądarce oraz test nieistniejącego `slug`.

### Kryteria akceptacji (Acceptance Criteria)
- [ ] **AC-05.1:** Mając utworzony ranking, kiedy twórca kliknie przycisk "Kopiuj link", wtedy pełny adres URL zawierający unikalny `slug` trafia do schowka systemowego i pojawia się komunikat potwierdzający.
- [ ] **AC-05.2:** Mając skopiowany link, kiedy inna osoba otworzy go w osobnej przeglądarce lub trybie incognito, wtedy widzi ten sam ranking wraz z aktualnymi pozycjami i wynikami.
- [ ] **AC-05.3:** Mając nieprawidłowy lub nieistniejący `slug` w adresie URL, kiedy użytkownik wejdzie na stronę, wtedy wyświetlana jest czytelna strona błędu `404` z linkiem powrotnym na stronę główną.
'@
    },
    @{
        id = "PB-06"
        title = "[PB-06] Walidacja danych i podstawowe bezpieczeństwo wejścia (NF)"
        labels = "type:non-functional,priority:must,sprint-1,sp:3"
        sprint1 = $true
        body = @'
### Wymaganie pozafunkcjonalne (NF)
Jako interesariusz chcę, aby formularze i API walidowały zakres ocen, wymagane pola, limity znaków i sanityzowały wejście (ochrona XSS), aby dane były spójne i bezpieczne.

**Metryka PBI:** Priorytet: Must (P1) | Wartość biznesowa: 80 | Rozmiar: 3 SP | Plan: Sprint 1

### Zadania wytwórcze (7 h)
- [ ] **T-21** (3 h, Igor Jankowski): Walidacja schematów wejściowych po stronie API (limity znaków, URL, zakres skali) i ochrona przed XSS.
- [ ] **T-22** (2 h, Igor Jankowski): Walidacja formularzy po stronie UI i ujednolicenie czytelnych komunikatów błędów przy polach.
- [ ] **T-23** (2 h, Tymon Jezionek): Testy negatywne (puste pola, ocena spoza skali, tagi `<script>`, przekroczony limit znaków).

### Kryteria akceptacji (Acceptance Criteria)
- [ ] **AC-06.1:** Mając dowolny formularz w aplikacji (ranking, pozycja, ocena), kiedy użytkownik wprowadzi dane naruszające reguły (puste pole wymagane, przekroczony limit znaków, błędny protokół URL), wtedy walidacja działa spójnie po stronie frontendu i backendu (HTTP `400`).
- [ ] **AC-06.2:** Mając pole tekstowe z wprowadzonym kodem HTML/JS (np. `<script>alert(1)</script>`), kiedy wpis zostanie zapisany i wyświetlony na liście, wtedy treść renderuje się jako bezpieczny tekst bez wykonania skryptu (brak podatności XSS).
- [ ] **AC-06.3:** Mając zapytania do bazy danych, kiedy przetwarzane są parametry wejściowe od użytkownika, wtedy wszystkie operacje wykorzystują zapytania parametryzowane (ORM / prepared statements), eliminując ryzyko SQL Injection.
'@
    },
    @{
        id = "PB-07"
        title = "[PB-07] Responsywny interfejs mobilny (RWD) dla głównych widoków (NF)"
        labels = "type:non-functional,priority:must,sprint-1,sp:3"
        sprint1 = $true
        body = @'
### Wymaganie pozafunkcjonalne (NF)
Jako oceniający korzystający ze smartfona chcę wygodnie przeglądać i oceniać ranking na ekranach od 360 px szerokości, aby móc zagłosować od razu po kliknięciu linku.

**Metryka PBI:** Priorytet: Must (P1) | Wartość biznesowa: 80 | Rozmiar: 3 SP | Plan: Sprint 1

### Zadania wytwórcze (5 h)
- [ ] **T-24** (3 h, Piotr Ratkowski): Stylowanie responsywne (RWD) formularzy, kart pozycji i tabeli wyników dla ekranów od 360 px.
- [ ] **T-25** (2 h, Tymon Jezionek): Testy RWD w narzędziach deweloperskich i na smartfonach (szerokości 360 px, 768 px, 1280 px).

### Kryteria akceptacji (Acceptance Criteria)
- [ ] **AC-07.1:** Mając widok tworzenia rankingu oraz stronę głosowania i wyników, kiedy strona jest otwierana w szerokościach `360 px`, `768 px` oraz `1280 px`, wtedy żaden element nie wywołuje poziomego przewijania (horizontal overflow) ani nie nakłada się na inne teksty.
- [ ] **AC-07.2:** Mając ekran smartfona (`360 px`), kiedy użytkownik wystawia ocenę, wtedy przyciski ocen oraz przycisk zatwierdzenia mają minimalny obszar dotyku `40x40 px` i są wygodnie klikalne bez powiększania ekranu.
'@
    },
    @{ id = "PB-08"; title = "[PB-08] Rejestracja i logowanie użytkowników"; labels = "type:functional,priority:must,sprint-2,sp:8"; sprint1 = $false; body = "Jako użytkownik chcę założyć konto i zalogować się (e-mail i hasło), aby przypisać rankingi i głosy do profilu oraz blokować wielokrotne głosowanie.`n`n**Metryka PBI:** Priorytet: Must (P1) | Wartość biznesowa: 85 | Rozmiar: 8 SP | Plan: Sprint 2" },
    @{ id = "PB-09"; title = "[PB-09] Edycja własnej oceny i blokada duplikatów"; labels = "type:functional,priority:should,sprint-2,sp:3"; sprint1 = $false; body = "Jako oceniający chcę zmienić wcześniej wystawioną ocenę zamiast dodawać drugi głos, aby wynik odzwierciedlał aktualną opinię.`n`n**Metryka PBI:** Priorytet: Should (P2) | Wartość biznesowa: 75 | Rozmiar: 3 SP | Plan: Sprint 2" },
    @{ id = "PB-10"; title = "[PB-10] Edycja i usuwanie rankingu oraz pozycji"; labels = "type:functional,priority:should,sprint-2,sp:3"; sprint1 = $false; body = "Jako twórca chcę edytować opis lub usuwać nieaktualne pozycje i rankingi, aby utrzymywać listę w aktualnym stanie.`n`n**Metryka PBI:** Priorytet: Should (P2) | Wartość biznesowa: 70 | Rozmiar: 3 SP | Plan: Sprint 2" },
    @{ id = "PB-11"; title = "[PB-11] Dodawanie propozycji przez uczestników"; labels = "type:functional,priority:should,sprint-2,sp:3"; sprint1 = $false; body = "Jako twórca chcę włączać lub wyłączać możliwość dopisywania pozycji przez uczestników, aby grupa mogła wspólnie rozwijać listę.`n`n**Metryka PBI:** Priorytet: Should (P2) | Wartość biznesowa: 65 | Rozmiar: 3 SP | Plan: Sprint 2" },
    @{ id = "PB-12"; title = "[PB-12] Krótkie komentarze przy ocenach"; labels = "type:functional,priority:should,sprint-3,sp:3"; sprint1 = $false; body = "Jako oceniający chcę dopisać krótkie uzasadnienie do oceny, aby inni znali powód mojego wyboru.`n`n**Metryka PBI:** Priorytet: Should (P2) | Wartość biznesowa: 60 | Rozmiar: 3 SP | Plan: Sprint 3" },
    @{ id = "PB-13"; title = "[PB-13] Zamykanie głosowania"; labels = "type:functional,priority:should,sprint-3,sp:2"; sprint1 = $false; body = "Jako twórca chcę zamknąć głosowanie po ustalonym terminie, aby zablokować nowe oceny i utrwalić ostateczny wynik.`n`n**Metryka PBI:** Priorytet: Should (P2) | Wartość biznesowa: 60 | Rozmiar: 2 SP | Plan: Sprint 3" },
    @{ id = "PB-14"; title = "[PB-14] Katalog publicznych rankingów i wyszukiwanie"; labels = "type:functional,priority:could,sprint-3,sp:5"; sprint1 = $false; body = "Jako odbiorca chcę przeglądać publiczne rankingi, filtrować je po kategorii i wyszukiwać po tytule, aby korzystać z gotowych zestawień.`n`n**Metryka PBI:** Priorytet: Could (P3) | Wartość biznesowa: 50 | Rozmiar: 5 SP | Plan: Sprint 3" },
    @{ id = "PB-15"; title = "[PB-15] Przełączanie sortowania i rozkład ocen"; labels = "type:functional,priority:could,sprint-3,sp:3"; sprint1 = $false; body = "Jako odbiorca chcę sortować po średniej, liczbie głosów lub nazwie oraz widzieć rozkład ocen, aby ocenić wiarygodność wyniku.`n`n**Metryka PBI:** Priorytet: Could (P3) | Wartość biznesowa: 45 | Rozmiar: 3 SP | Plan: Sprint 3" },
    @{ id = "PB-16"; title = "[PB-16] Wydajność dla większych rankingów (NF)"; labels = "type:non-functional,priority:could,sprint-3,sp:3"; sprint1 = $false; body = "Jako użytkownik chcę, aby ranking zawierający co najmniej 100 pozycji i 500 ocen ładował się poniżej 1,5 s (95. percentyl), aby praca była płynna.`n`n**Metryka PBI:** Priorytet: Could (P3) | Wartość biznesowa: 40 | Rozmiar: 3 SP | Plan: Sprint 3" },
    @{ id = "PB-17"; title = "[PB-17] Eksport wyników do pliku CSV/PDF"; labels = "type:functional,priority:wont,sp:5"; sprint1 = $false; body = "Jako twórca chcę wyeksportować podsumowanie rankingu do pliku CSV lub PDF, aby zarchiwizować wyniki poza aplikacją.`n`n**Metryka PBI:** Priorytet: Won't (P4) | Wartość biznesowa: 25 | Rozmiar: 5 SP | Plan: Poza MVP" }
)

Write-Host "=== Tworzenie 17 zgłoszeń Product Backlogu ===" -ForegroundColor Cyan
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)
$tmpBody = Join-Path $env:TEMP "rankit-issue-body.md"

foreach ($item in $issues) {
    if ($DryRun) {
        $ms = if ($item.sprint1) { " --milestone '$milestoneTitle'" } else { "" }
        Write-Host "[DRY-RUN] gh issue create --repo $Repo --title `"$($item.title)`" --label `"$($item.labels)`"$ms"
    } else {
        [System.IO.File]::WriteAllText($tmpBody, $item.body, $utf8NoBom)
        $argsList = @("issue", "create", "--repo", $Repo, "--title", $item.title, "--label", $item.labels, "--body-file", $tmpBody)
        if ($item.sprint1) {
            $argsList += @("--milestone", $milestoneTitle)
        }
        $url = & gh @argsList
        Write-Host "Utworzono $($item.id): $url" -ForegroundColor Green
    }
}

if (Test-Path $tmpBody) { Remove-Item $tmpBody -Force }
Write-Host "`nGotowe! Teraz dodaj zgłoszenia do GitHub Projects zgodnie z docs/INSTRUKCJA-GITHUB-PROJECTS.md." -ForegroundColor Yellow
