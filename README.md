# Dorzecze · prototyp 0.4

Rozbij obóz, uruchom wędzarnię i przygotuj następcę. Testowa mapa ma 52 × 52 m. Gra działa lokalnie i ma eksperymentalny podgląd obecności graczy przez LAN.

## Uruchomienie

Code → Download ZIP → rozpakuj → Godot 4.8 Standard → Importuj → project.godot → F5. Sterowanie klawiaturą i myszą. Startujesz w FPP z siekierą. V przełącza na TPP zza ramienia. Turkusowa postać to Lena. H otwiera pomoc. Gra rusza od razu.

1. Przytrzymaj E przy startowej sośnie. Po zebraniu 6 drewna naciśnij B i F. Lena zacznie odkładać drewno do schowka.
2. Zwróć się w stronę zombie i przytrzymaj LPM lub spację. Po ugryzieniu masz 18 sekund na X. Zatamuj krwawienie klawiszem 3. Utrata ręki spowalnia pracę i ataki. Następne ugryzienie zabija.
3. Zbieraj dalej i naciśnij Q przy namiocie. Potrzebujesz 13 drewna w schowku na trzy budynki i po 1 na każdą rację.
4. W G wybierz kolejno 1, 2 i 3. Zamknij panel, aby minął cykl 20 sekund. Wróć do G i użyj 4, później 6, by sprzedać rację za 10 kapsli. Klawisz 5 przełącza pracę Jana za 2 kapsle od racji. Kupiec ma odnawialny budżet.
5. W P wybierz 1, by przyjąć dorosłego dziedzica. Po śmierci wciśnij R. Dziedzic odzyskuje punkty rozwoju i otrzymuje +15% ruchu. Bez dziedzica zaczynasz nowy ród. Schowek, obóz, firma i rozwój konta pozostają w obu przypadkach.

## Ekwipunek

I otwiera okno z kursorem i zatrzymuje grę. Każdy z 12 rodzajów przedmiotów ma własne pole. Limit 12 kg dotyczy zawartości torby. Założony sprzęt nie obciąża torby. Wybierz przedmiot i kliknij Użyj lub Załóż. Dolne pola pozwalają zdejmować wyposażenie. Usuń 1 szt. bezpowrotnie kasuje rzecz.

W obu wrakach przy drodze znajdziesz złom i tkaninę. Po przeszukaniu obu otwórz Wytwarzaj, kliknij Plecak, wybierz go w siatce i w Opisie kliknij Załóż. Udźwig wzrośnie do 24 kg. Kamizelka łagodzi obrażenia, buty wydłużają sprint, a ostrze wzmacnia siekierę. Filtr działa na skraju mapy.

Przy namiocie otwórz Schowek i kliknij Odłóż lub Pobierz. Shift przenosi cały stos. Drewno i racje są wspólne z produkcją. Zakładka Kupiec pozwala wydać kapsle. Po śmierci przepada zawartość torby i wszystkie ulepszenia noszone przez postać. Podstawowa siekiera jest stała. Nowa postać dostaje dwie wody i bandaż.

## Sterowanie

| Klawisz | Działanie |
| --- | --- |
| WASD, LPM lub spacja | Ruch i atak w kierunku patrzenia w zasięgu 2,55 m |
| V | FPP ↔ TPP. Mysz obraca kamerę, kliknięcie przywraca przechwytywanie |
| Shift | Sprint z ograniczoną kondycją |
| 1 / 2 / 3 / 4 | Woda, racja, bandaż, apteczka z torby |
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

Gra czyta także starsze zapisy. Przed aktualizacją zachowaj kopię user://camp-v1.json, bo po zapisaniu starszy prototyp nie odczyta nowego formatu. Zapis co 10 s gry, przy interakcjach i zwykłym zamknięciu. Po powrocie gra oblicza starzenie, punkty i ograniczoną produkcję według lokalnego zegara. Lena offline dodaje średnio 1 drewno na 10 s do 100 sztuk. Następnie produkcja rozlicza zapas. Nie ma walki, głodu ani postępu infekcji poza grą. Po śmierci czas rodu czeka na R. Przeciwnicy i niedokończona dostawa resetują się przy uruchomieniu.

Domy blokują gracza. Brak pełnych kolizji scenerii i omijania domów przez NPC. W ciasnych miejscach kamera TPP zbliża się do oczu postaci. Budynki mają stałe pozycje względem namiotu, mogą się nakładać na otoczenie. Jan jest symulowany w panelu. Opiekun dziecka to status. Starzenie ma próg wieku, a rany obejmują na razie lewą rękę. Brak trwałego serwera MMO.

## Dalszy kierunek

- Serwer zarządzający wspólnym stanem, czasem i prawami dostępu. Otwarte osady, działki graczy, przedsiębiorstwa, sklepy i transport między osadami.
- Region z niewyczerpywalnymi zasobami o różnej wydajności. Las, czarnoziem, kopalnie i energia rzeczna.
- Dowolna zabudowa, profesje NPC, pełne łańcuchy produkcji i możliwość gry solo.
- Genealogia, choroby, protezy, hordy i obrona osad.

## Test

Test ekwipunku uruchom przez `godot --headless --script test_inventory.gd --quit-after 60`.

Uruchom w katalogu projektu `godot --headless --script test.gd --quit-after 60`. Test korzysta z osobnego zapisu. Sprawdź obecność PASS oraz brak błędów skryptów.
