# Dorzecze · prototyp 0.8

Rozbij obóz, uruchom wędzarnię i przygotuj następcę. Testowa mapa ma 52 × 52 m. Gra działa lokalnie i ma eksperymentalny podgląd obecności graczy przez LAN.

## Uruchomienie

Code → Download ZIP → rozpakuj → Godot 4.8 Standard → Importuj → project.godot → F5. Sterowanie klawiaturą i myszą. Startujesz w FPP z siekierą. V przełącza na TPP zza ramienia. Turkusowa postać to Lena. H otwiera pomoc. Gra rusza od razu.

1. Obróć się w lewo do pierwszej sosny. Przytrzymaj LPM z siekierą (4 trafienia, z ulepszonym ostrzem 2). Poczekaj na upadek drzewa i wciśnij E przy pniu. Zbierzesz do 8 drewna, zależnie od udźwigu. Reszta zostaje na ziemi. Sosna odrasta po 120 s od ścięcia, jeśli drewno zostało zebrane i teren jest wolny. Stan lasu jest zapisywany lokalnie, także w trybie LAN. Po zebraniu 6 drewna naciśnij B, kliknij Obóz i ustaw zielony podgląd lewym przyciskiem myszy. Podejdź do namiotu i wciśnij F. Lena zacznie odkładać drewno do schowka.
2. Zwróć się w stronę zombie i przytrzymaj LPM lub spację. Po pierwszym ugryzieniu w kończynę masz 45 sekund na reakcję. Z piłą w plecaku otwórz N, wybierz opcję i potwierdź klawiszem E. Ugryzienie od tyłu zakaża tułów bez możliwości amputacji. Zatamuj krwawienie klawiszem 3. Utrata ręki spowalnia pracę i ataki. Następne ugryzienie zabija.
3. Zbieraj dalej i naciśnij Q przy namiocie. Potrzebujesz 13 drewna w schowku na trzy budynki i po 1 na każdą rację.
4. W B wybierz i postaw pole, kurnik i wędzarnię. Powtórz B dla każdej budowli. Zamknij panel, aby minął cykl 20 sekund. Wróć do G i użyj 4, później 6, by sprzedać rację za 10 kapsli. Klawisz 5 przełącza pracę Jana za 2 kapsle od racji. Kupiec ma odnawialny budżet.
5. W P wybierz 1, by przyjąć dorosłego dziedzica. Po śmierci wciśnij R. Dziedzic odzyskuje punkty rozwoju i otrzymuje +15% ruchu. Bez dziedzica zaczynasz nowy ród. Schowek, obóz, firma i rozwój konta pozostają w obu przypadkach.

## Pierwsze minuty

Nowy start daje 35 sekund osłony przed atakiem. Atak kończy osłonę. Podczas gry solo otwarte panele zatrzymują symulację. Zamknij je przez Esc. Jeśli widzisz ekran śmierci, naciśnij R. F2 pokazuje FPS, liczbę obiektów oraz czas do autozapisu. F3 przełącza cienie. Domyślnie są wyłączone.

Na północy mapy są trzy otwarte budynki. Wejdź od południa i naciśnij L. MED daje leki, SKL prowiant, a POL pistolet i 12 nabojów. Po 180 s można wrócić po zapasy. Z zmienia broń, R ładuje magazynek (8), LPM strzela w kierunku celownika. Strzały przyciągają dalsze zombie w świecie gospodarza. Pistolet i amunicja są osobnym wyposażeniem postaci i przepadają przy śmierci.

Piłę znajdziesz w ambulatorium (L), kupisz za 8 kapsli (K) lub wykonasz z 1 drewna i 2 złomu. Jest wielorazowa. N otwiera kartę zdrowia. Czas na decyzję jest wstrzymany w panelu. Zakażenie kończyny w grze można zatrzymać kosztem jej utraty. Każda amputacja wymaga piły. Sama piła oznacza 4 s animacji, utratę 35 HP i krwawienie. Medyk przy obozie pobiera 8 kapsli (2 s). Poza obozem można zużyć apteczkę (4 s) lub bandaż (4 s, krwawienie po zabiegu). Wymagany jest zapas czasu na cały zabieg. Esc przerywa go bez pobrania kosztu. Zombie nadal się zbliżają. Utrata kończyny jest trwała dla tej postaci.

W obozie przyciski w N pozwalają zamówić protezę za 3 złomu i 2 drewna lub opatrzenie ran za 8 kapsli. Utrata nogi spowalnia postać, utrata ręki spowalnia pracę. Proteza przywraca sprawność w symulacji. Leczenie nie usuwa zakażenia.

## Osada i rodzina

O otwiera działki. Najpierw sprzedaj kilka racji w G, dołóż drewno do schowka i odłóż kapsle na pensje. Kup kopalnię, hutę i skład (1–3), wyznacz pracowników (4–5), serwisuj urządzenia (6), wybierz ładunek (7) i włącz kontrakt (8). Klawisz 9 przekazuje metal do schowka jako złom. Konwoje i działki są symulowane w panelu. Obóz na północy zwiększa wydobycie, brzeg pozwala hucie działać bez opału, a dolina zwiększa plony.

P pozwala przyjąć do trójki dzieci, wybrać następcę (7), przeglądać kronikę (8) i oddać władzę dorosłemu potomkowi od 40 roku życia (9). Starsza postać traci sprawność. Rodzeństwo pozostaje w historii rodziny.

## Ekwipunek

I otwiera kartę postaci z obracanym modelem 3D (przeciągnij postać myszą). Zakładka Staty pokazuje efektywne parametry walki, ruchu i wyniki obecnego życia. Licznik pokonanych zombie działa w solo i dla gospodarza. Okno pokazuje kursor i zatrzymuje grę. Widzisz tylko posiadane rzeczy. Prawy przycisk myszy używa przedmiotu lub zakłada sprzęt. Limit 12 kg dotyczy zawartości torby. Założony sprzęt nie obciąża torby. Wybierz przedmiot i kliknij Użyj lub Załóż. Dolne pola pozwalają zdejmować wyposażenie. Usuń 1 szt. bezpowrotnie kasuje rzecz.

W obu wrakach przy drodze znajdziesz złom i tkaninę. Po przeszukaniu obu otwórz Wyrób, kliknij Plecak, wybierz go w siatce i w Opisie kliknij Załóż. Udźwig wzrośnie do 24 kg. Kamizelka łagodzi obrażenia, buty wydłużają sprint, a ostrze wzmacnia siekierę. Filtr działa na skraju mapy.

Przy namiocie otwórz Schowek i kliknij Odłóż lub Pobierz. Shift przenosi cały stos. Drewno i racje są wspólne z produkcją. W zakładce Schowek liczby oznaczają plecak / obóz. K przy namiocie lub w sklepie SKL otwiera handel. Kliknij ofertę, aby kupić. PPM na przedmiocie w sklepie sprzedaje jedną sztukę. Po śmierci przepada zawartość torby i wszystkie ulepszenia noszone przez postać. Podstawowa siekiera jest stała. Nowa postać dostaje dwie wody i dwa bandaże.

## Sterowanie

| Klawisz | Działanie |
| --- | --- |
| WASD, LPM lub spacja | Ruch i atak w kierunku patrzenia w zasięgu 2,65 m |
| V | FPP ↔ TPP. Mysz obraca kamerę, kliknięcie przywraca przechwytywanie |
| Shift | Sprint z ograniczoną kondycją |
| 1 / 2 / 3 / 4 | Woda, racja, bandaż, apteczka z torby |
| M | Mapa. Szukaj wraków przy drodze |
| L | Przeszukaj wrak z bliska. Woda i złom odnawiają się po 120 s |
| E, B, C | Zbierz drewno, postaw obóz, postaw spowalniającą palisadę za 3 drewna |
| F, Q, T | Włącz pracę Leny, odłóż drewno, pobierz sztukę |
| I / N | Ekwipunek, sprzęt i statystyki / zdrowie i leczenie |
| P | Ród, przyjęcie następcy, nauka i premie konta |
| G | Produkcja i sprzedaż przy obozie |
| Esc | Zamknij panel lub uwolnij kursor |

Otwarte panele zatrzymują lokalną symulację. Zamknij je, żeby ruszyły zegary. Wiek biologiczny rośnie o rok na 24 godziny. Doba zegara gry trwa 30 min. Na potrzeby testu punkt postaci przybywa co 90 s, konta co 300 s.

## Sieć testowa

Na dwóch komputerach w zaufanej sieci lokalnej uruchom tę samą wersję. Gospodarz wciska F7 (UDP 27841). Gość kopiuje sam adres IP gospodarza i w grze wciska J. F9 rozłącza. Panele muszą być zamknięte. Do 8 osób widzi nawzajem swoje niebieskie postacie i ich zniknięcie po śmierci. Gospodarz steruje wspólnymi zombie, ich zdrowiem i przyjmuje trafienia. Po rozłączeniu wracają lokalne zombie. Ekwipunek, obrażenia gracza, budowa, zapasy, czas i produkcja pozostają lokalne. Panele nie zatrzymują przeciwników innych graczy. Brak uwierzytelnienia. Nie wystawiaj portu w internecie.

## Zapis i ograniczenia

Gra czyta także starsze zapisy. Przed aktualizacją zachowaj kopię user://camp-v1.json, bo po zapisaniu starszy prototyp nie odczyta nowego formatu. Zapis w tle co 10 s gry, przy interakcjach i zwykłym zamknięciu. Po powrocie gra oblicza starzenie, punkty i ograniczoną produkcję według lokalnego zegara. Lena offline dodaje średnio 1 drewno na 10 s do 100 sztuk. Następnie produkcja rozlicza zapas. Nie ma walki, głodu ani postępu infekcji poza grą. Po śmierci czas rodu czeka na R. Przeciwnicy i kurs Leny resetują się przy uruchomieniu. Stan wysyłek z działek jest zapisywany.

Postać i zombie uwzględniają ściany domów oraz wraki. Część dekoracji nadal nie ma kolizji. W ciasnych miejscach kamera TPP zbliża się do oczu postaci. B otwiera wybór budynku, R obraca, LPM lub Enter zatwierdza, PPM albo Esc anuluje. C otwiera podgląd palisady. Przy namiocie budowa korzysta również z drewna ze schowka. Jeden obóz, jedno pole, jeden kurnik i jedna wędzarnia na zapis. Palisady można powtarzać. Jan jest symulowany w panelu. Opiekun dziecka to status. Rany obejmują lewą rękę, lewą nogę i tułów. Brak trwałego serwera MMO.

## Dalszy kierunek

- Serwer zarządzający wspólnym stanem, czasem i prawami dostępu. Otwarte osady, działki graczy, przedsiębiorstwa, sklepy i transport między osadami.
- Region z niewyczerpywalnymi zasobami o różnej wydajności. Las, czarnoziem, kopalnie i energia rzeczna.
- Dowolna zabudowa, profesje NPC, pełne łańcuchy produkcji i możliwość gry solo.
- Genealogia, choroby, protezy, hordy i obrona osad.

## Test

Zakupy, sprzedaż, budowę i zamach sprawdza `godot --headless --script test_shop.gd --quit-after 60`.

Test startu trwa 100 sekund. Uruchom `godot --headless --script test_start.gd --max-fps 60`. Testuje autozapisy, śmierć i odrodzenie. Test dzielnicy i kontraktów uruchom przez `godot --headless --script test_district.gd --quit-after 60`.

Test LAN w dwóch terminalach uruchom kolejno przez `godot --headless --script test_lan.gd -- host` i w ciągu sekundy `godot --headless --script test_lan.gd`.

Test ekwipunku uruchom przez `godot --headless --script test_inventory.gd --quit-after 60`.

Uruchom w katalogu projektu `godot --headless --script test.gd --quit-after 60`. Test korzysta z osobnego zapisu. Sprawdź obecność PASS oraz brak błędów skryptów.
