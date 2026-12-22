# Dorzecze · prototyp 0.2

Rozbij obóz, uruchom wędzarnię i przygotuj następcę. Testowa mapa ma 52 × 52 m. Gra działa lokalnie i ma eksperymentalny podgląd obecności graczy przez LAN.

## Uruchomienie

Code → Download ZIP → rozpakuj → Godot 4.8 Standard → Importuj → project.godot → F5. Sterowanie jest klawiaturowe. Pomarańczowa postać to ty, turkusowa to Lena. Gra rusza od razu.

1. Przytrzymaj E przy startowej sośnie. Po zebraniu 6 drewna naciśnij B i F. Lena zacznie odkładać drewno do schowka.
2. Przytrzymaj spację, gdy zbliżą się zombie. Po ugryzieniu masz 18 sekund na X. Utrata ręki spowalnia pracę i ataki. Następne ugryzienie zabija.
3. Zbieraj dalej i naciśnij Q przy namiocie. Potrzebujesz 13 drewna w schowku na trzy budynki i po 1 na każdą rację.
4. W G wybierz kolejno 1, 2 i 3. Zamknij panel, aby minął cykl 20 sekund. Wróć do G i użyj 4, później 6, by sprzedać rację za 10 kapsli. Klawisz 5 przełącza pracę Jana za 2 kapsle od racji. Kupiec ma odnawialny budżet.
5. W P wybierz 1, by przyjąć dorosłego dziedzica. Po śmierci wciśnij R. Dziedzic odzyskuje punkty rozwoju i otrzymuje +15% ruchu. Bez dziedzica zaczynasz nowy ród. Schowek, obóz, firma i rozwój konta pozostają w obu przypadkach.

## Sterowanie

| Klawisz | Działanie |
| --- | --- |
| WASD, spacja | Ruch i automatyczny atak najbliższego zombie w zasięgu 2,55 m |
| V | Widok z góry → TPP → FPP. Mysz obraca kamerę, kliknięcie przywraca przechwytywanie |
| M | Mapa. Szukaj wraków przy drodze |
| L | Przeszukaj wrak z bliska. Woda i złom odnawiają się po 120 s |
| E, B, C | Zbierz drewno, postaw obóz, postaw spowalniającą palisadę za 3 drewna |
| F, Q, T | Włącz pracę Leny, odłóż drewno, pobierz sztukę |
| I | Woda, jedzenie przy obozie, opatrunki i crafting |
| P | Ród, przyjęcie następcy, nauka i premie konta |
| G | Produkcja i sprzedaż przy obozie |
| Esc | Zamknij panel lub uwolnij kursor |

Otwarte panele zatrzymują lokalną symulację. Zamknij je, żeby ruszyły zegary. Wiek biologiczny rośnie o rok na 24 godziny. Doba zegara gry trwa 30 min. Na potrzeby testu punkt postaci przybywa co 90 s, konta co 300 s.

## Sieć testowa

Na dwóch komputerach w zaufanej sieci lokalnej uruchom tę samą wersję. Gospodarz wciska F7 (UDP 27841). Gość kopiuje sam adres IP gospodarza i w grze wciska J. F9 rozłącza. Panele muszą być zamknięte. Do 8 osób widzi nawzajem swoje niebieskie postacie i ich zniknięcie po śmierci. Pozycja, obrót i widoczność to jedyne synchronizowane dane. Zombie, walka, czas i majątek są lokalne. Brak uwierzytelnienia. Nie wystawiaj portu w internecie.

## Zapis i ograniczenia

Gra czyta także zapis 0.1. Przed aktualizacją zachowaj kopię user://camp-v1.json, bo po zapisaniu starszy prototyp nie odczyta nowego formatu. Zapis co 10 s gry, przy interakcjach i zwykłym zamknięciu. Po powrocie gra oblicza starzenie, punkty i ograniczoną produkcję według lokalnego zegara. Lena offline dodaje średnio 1 drewno na 10 s do 100 sztuk. Następnie produkcja rozlicza zapas. Nie ma walki, głodu ani postępu infekcji poza grą. Po śmierci czas rodu czeka na R. Przeciwnicy i niedokończona dostawa resetują się przy uruchomieniu.

Sceneria bez pełnych kolizji. Budynki mają stałe pozycje względem namiotu, mogą się nakładać na otoczenie. Jan jest symulowany w panelu. Opiekun dziecka to status. Starzenie ma próg wieku, a rany obejmują na razie lewą rękę. Brak trwałego serwera MMO.

## Dalszy kierunek

- Serwer zarządzający wspólnym stanem, czasem i prawami dostępu. Otwarte osady, działki graczy, przedsiębiorstwa, sklepy i transport między osadami.
- Region z niewyczerpywalnymi zasobami o różnej wydajności. Las, czarnoziem, kopalnie i energia rzeczna.
- Dowolna zabudowa, profesje NPC, pełne łańcuchy produkcji i możliwość gry solo.
- Genealogia, choroby, protezy, hordy i obrona osad.

## Test

Uruchom w katalogu projektu `godot --headless --script test.gd --quit-after 60`. Test korzysta z osobnego zapisu. Sprawdź obecność PASS oraz brak błędów skryptów.
