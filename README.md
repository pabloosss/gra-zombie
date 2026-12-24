# Dorzecze · prototyp 0.21

### Nowe dzielnice i budowanie

M otwiera mapę. W czterech dzielnicach znajdziesz 8 domów i 8 budynków gospodarczych i usługowych. Wejdź od południa i użyj E lub L. Złoty prostokąt oznacza dom, turkusowy oznacza inny budynek, szary oznacza przeszukany. Na obrzeżach są też Arsenał, Strażnica, Kopalnia i Przystań.

W menu B ostatni rząd zawiera gotowe budynki. Dom z łóżkiem i magazyn ze schowkiem kosztują po 18 drewna. Wiata kosztuje 12 drewna. R obraca, LPM stawia, PPM anuluje. Po ustawieniu można rozbierać poszczególne moduły.

### Broń

F4 pozwala sprawdzić wszystkie modele w osadzie pokazowej. Użyj 5 do zmiany modelu, Z do przełączania między bronią palną i walką wręcz, R do przeładowania. Każdy model zachowuje osobny magazynek. Zapas amunicji jest wspólny.

| Model | Gdzie szukać | Pojemność | Zasięg | Cechy |
|---|---|---:|---:|---|
| P8 | Posterunek POL | 8 | 32 m | Uniwersalny |
| Ryś 15 | Arsenał na północnym zachodzie | 15 | 23 m | Szybki ogień |
| Kruk 6 | Strażnica na północnym wschodzie | 6 | 32 m | Trafia drugiego zombie do 4 m za pierwszym na linii strzału |

### Rozkazy

Postaw znacznik na mapie M, zamknij ją i przy obozie wybierz Y → S → 3. Wybierz mieszkańca z listy. W wysyła go na wartę, P uruchamia patrol między obozem a wybranym punktem. NPC pamięta cel po usunięciu znacznika. O daje 30 sekund odpoczynku i poprawia nastrój. Z przywraca pracę, C odwołuje rozkazy całej osady. F zmienia zasady walki między obroną osady, samoobroną i oszczędzaniem amunicji. Rozkazy wstrzymują zwykłą pracę. Podczas ataku obrona ma pierwszeństwo.


### Rodziny i firmy

W obozie wybierz Y → S → 2. Zobaczysz dom, partnera, dziecko, zapas firmy i nastawienie do gracza. F4 otwiera pokaz z rodzinną kuchnią przy oknie domu po stronie dodatniej osi Z. Podejdź do markizy i użyj E.

Po dwóch udanych spotkaniach wolni mieszkańcy z nastrojem od 45% mogą stworzyć rodzinę. Przy włączonej budowie i dostępnym kupcu para wydaje 8 kapsli na dom. Po czterech kolejnych okresach po 30 sekund z nastrojem obojga od 50% pojawia się jedno dziecko. Pozostaje w domu i nie dorasta. Właściciel z co najmniej 6 kapslami wydaje 4 na firmę i 2 na sztukę towaru. Kuchnia sprzedaje racje, apteka bandaże, warsztat złom. Handel przy oknie jest automatyczny.

Rany i nierówne zarobki obniżają nastrój. Spór osłabia więzi. Przy nastroju poniżej 25% i zaufaniu poniżej 40% pojawia się ostrzeżenie. Trzy kolejne takie oceny pozwalają NPC odejść po zakończeniu bieżącego zadania. E → 7 przekazuje 3 kapsle i poprawia nastrój oraz zaufanie. Symulacja działa w aktywnej osadzie poza alarmem.


Rozbij obóz, uruchom wędzarnię i przygotuj następcę. Testowa mapa ma 104 × 104 m. Gra działa lokalnie i ma eksperymentalny tryb LAN.

**F4 otwiera osadę pokazową** z dziesięcioma mieszkańcami i trzema ocalałymi na mapie. Przytrzymaj Tab, żeby obejrzeć osadę z góry. Przy ognisku naciśnij E. Po lewej stronie namiotu jest pole. Maja pracuje tam od początku. Wciśnij X przy polu i 7, żeby przejąć uprawę. G, O, P i U otwierają klikalne panele. Zamknij je przez Esc, aby obserwować pracę. Ponowne F4 przywraca zwykłą grę. Pokaz nie zapisuje postępów. Wejście do pokazu zapisuje zwykłą grę. W LAN najpierw zakończ połączenie przez F9.

![Osada pokazowa w Dorzeczu](docs/osada12.jpg)

*Render geometrii osady w Blenderze. Godot ma własne oświetlenie, efekty, roślinność, napisy i interfejs.*

## Życie osady

Przy namiocie otwórz **Y → S**. Zobaczysz prywatne portfele, zarobki, zakupy, nastroje, przyjaźnie i ostatnie wydarzenia. **1** w tym panelu wstrzymuje lub wznawia samodzielną budowę. Rozmowy i zakupy osobiste pozostają aktywne. **E** przy mieszkańcu pokazuje jego finanse i najbliższą osobę.

- Pensje za wydobycie, wytop i pakowanie (1 kapsel) oraz wędzenie (2) trafiają do pracowników. Medyk otrzymuje opłatę za przeprowadzony zabieg. Za dostawy drewna, mięsa, plonów i towarów, patrol oraz obronę płaci rynek z dostępnego budżetu. Nie ma gwarancji wypłaty za te usługi po wyczerpaniu budżetu kupca.
- Po około 50 sekundach aktywnej gry mieszkańcy szukają partnera do rozmowy lub budowy. Spotkania wzmacniają więzi. Znajomi szybciej budują razem i mogą pomóc sobie finansowo. Śmierć bliskiej osoby obniża nastrój. Po spotkaniach mieszkańcy mogą kupić posiłek, buty lub kamizelkę.
- Dwie osoby mogą kupić materiały i wznieść studnię (10 kapsli), do dwóch latarni (po 4) i skrzynię (6). Budują brakujące obiekty, jeśli stać je na zakup i znajdą miejsce. Koszt rozliczają po ukończeniu pracy. Nie pobierają drewna z Twojego schowka. Alarm przerywa pracę do zakończenia walki. Zmiana stanowiska uczestnika lub zablokowanie miejsca może anulować projekt.
- W pokazie **F4** obserwuj ognisko przez około minutę przy zamkniętych panelach. W zwykłej grze portfele, relacje i stan budowy zapisują się lokalnie. Podczas nieobecności rozliczane są dotychczasowe cykle produkcyjne i związane z nimi pensje. Spotkania i prace budowlane wymagają aktywnej gry.
- Test: `godot --headless --script test_community.gd`.

## Rekrutacja i przydziały

1. Rozbij obóz za 6 drewna lub otwórz pokaz przez **F4**. Otwórz mapę **M** i szukaj żółtych plusów. Kaja czeka przy tartaku, Witek przy szklarni, a Borys przy radiostacji.
2. Podejdź do ocalałego i wybierz **E → 1**. Zaproszenie jest bezpłatne. Kliknij stanowisko lub wybierz **P**, żeby wysłać nowego mieszkańca na patrol. Zamknięcie okna po zaproszeniu też uruchamia patrol.
3. Przy namiocie wybierz **Y → R**. Kliknij mieszkańca i stanowisko. Zajęte stanowisko powoduje zamianę obowiązków. Wolne po zmarłym może przejąć osoba z patrolu. Przeniesienie na stanowisko produkcyjne włącza pracę, w tym obowiązujące płace. Przydział można też zmienić w rozmowie. Do zmiany drwala albo kuriera poczekaj na dostarczenie ładunku.
4. Zdrowie, sprzęt i zakażenie pozostają przy osobie. Sprzęt zmarłego możesz odzyskać przy ciele także po zatrudnieniu zastępcy. Rekrutacja jest lokalna. Kaja, Witek i Borys są dostępni od początku. Nowe osoby pojawiają się w trakcie gry.

### Kolejni ocalali

Co 90–150 sekund aktywnej rozgrywki pojawia się losowy kandydat w miejscu dostępnym pieszo. Powiadomienie pokazuje imię i specjalizację. Na mapie **M** szukaj żółtego plusa. Otwórz rozmowę przez **E**, żeby sprawdzić oceny przed zaproszeniem. W panelu **Y → R** zmieniaj strony strzałkami. Wybierz mieszkańca, żeby zobaczyć wszystkie oceny.

### Doświadczenie mieszkańców

W rozmowie **E** i na karcie mieszkańca **Y → R** sprawdzisz poziomy, premie i punkty doświadczenia (PD). Paski na liście pokazują postęp w umiejętności związanej z pełnioną funkcją. Przy obronie zobaczysz postęp walki. O awansie informuje powiadomienie po lewej stronie ekranu.

| Umiejętność | Za co mieszkaniec zdobywa PD | Premia na poziom 2–5 / 6–10 |
|---|---|---|
| Rolnictwo | 10 za obsianie rzędu, 15 za dostarczenie plonu, 12 za mięso z kurnika | +15% / +6% tempa pracy |
| Walka | 12 za trafienie, 20 łącznie za cios kończący | +12% / +4,8% tempa ataku |
| Wyrąb | 4 za uderzenie w drzewo, 3 za dostarczenie drewna | +15% / +6% tempa ścinania |
| Rzemiosło | 12 za dostarczenie partii z kopalni, huty, wędzarni lub zakładu konserw | +15% / +6% tempa pracy |
| Sprawność | 0,22 za metr marszu w terenie, 8 za ukończony transport handlowy | +6% / +2,4% szybkości ruchu |

Pierwszy awans wymaga 40 PD. Każdy kolejny próg rośnie o 20 PD. Nadwyżka przechodzi na następny poziom, maksymalny poziom to 10. Nauka działa w aktywnej grze dla mieszkańców osady. Sam przydział, czekanie i produkcja offline nie dodają PD. Umiejętności i postęp pozostają przy osobie po zmianie stanowiska oraz zapisie. Test awansów uruchom przez `godot --headless --script test_learning.gd`.

Losowy kandydat ma jedną ocenę 5, pozostałe od 1 do 4. Oceny i czas do następnego przybycia są zapisywane. Premie obowiązują podczas aktywnej symulacji. Produkcja offline zachowuje dotychczasowe tempo. Na mapie czeka do pięciu losowych kandydatów poza początkową trójką. Najstarsza zdrowa osoba bez sprzętu, z dala od gracza i poza walką może odejść. Przy braku miejsca gra ponawia próbę po 10 sekundach. Osoby przyjęte do osady nie podlegają rotacji.

Test przybywania i umiejętności uruchom przez `godot --headless --script test_arrivals.gd`. Test rekrutacji uruchom przez `godot --headless --script test_recruitment.gd`.

## Obrona osady i wyprawy

- **F4 → F6** uruchamia najazd w osadzie pokazowej i kończy osłonę. W zwykłej grze pierwszy najazd może nastąpić po 100 sekundach aktywnej gry z obozem bez osłony. Kolejne mają co najmniej 120 sekund odstępu.
- Mieszkańcy osady przerywają pracę, gdy zombie podejdą na 11,5 m od namiotu. Do jednego celu rusza do dwóch obrońców. Po walce wracają do obowiązków. Nina i Ada pozostają przy swoich punktach. Mogą bronić się w pobliżu stanowiska. Napastnik, który utrzyma się 5 sekund przy namiocie, może zniszczyć jedną rację. W LAN obroną kieruje host, postacie pracowników pozostają lokalne.
- **M** pokazuje trzy dodatkowe miejsca i drogi dojścia. W tartaku znajdziesz drewno i złom, w szklarni żywność i wodę, w radiostacji apteczkę i złom. Podejdź do skrzyni z żółtą pokrywą i naciśnij **E**. Zapasy odnawiają się po 180 sekundach. Na starych zapisach gra szuka wolnego terenu dla nowych punktów.
- Test obrony i wypraw uruchom przez `godot --headless --script test_watch.gd`.

## Pierwsze minuty

- Idź od startu prosto do asfaltu. Pomarańczowy plecak leży po prawej. Podnieś go przez E i załóż w I. Wzdłuż drogi znajdziesz też wodę, konserwy i apteczki. Zapasy odnawiają się po 180 sekundach.
- Podejdź do pracownika i naciśnij E, żeby porozmawiać. Wybierz 1, aby zmienić przydział, 2, aby przyjąć lub oddać jednorazowe zlecenie, 3, aby oznaczyć stanowisko, albo 4, żeby pracownik poszedł za tobą. Ponowne 4 odsyła go do pracy. Towarzyszyć może jedna osoba do końca sesji lub śmierci. W tym czasie jej praca stoi. Jeśli obok jest kilka obiektów, wybierz czynność kółkiem myszy. Przy Ninie otworzysz handel, przy Adzie kartę zdrowia. Kółkiem wybierz ich rozmowę ze zleceniem. HUD pokazuje pierwsze aktywne zlecenie.
- F4 pozwala sprawdzić pełną osadę bez zbierania surowców. Po zamknięciu paneli obserwuj pracowników przez 20 sekund, potem sprawdź zapasy w G i O.

## Uruchomienie

Code → Download ZIP → rozpakuj → Godot 4.8 Standard → Importuj → project.godot → F5. Sterowanie klawiaturą i myszą. Startujesz w FPP z siekierą. V przełącza na TPP zza ramienia. Turkusowa postać to Lena. H otwiera pomoc. Gra rusza od razu.

1. Obróć się w lewo do pierwszej sosny. Przytrzymaj LPM z siekierą (4 trafienia, z ulepszonym ostrzem 2). Poczekaj na upadek drzewa i wciśnij E przy pniu. Zbierzesz do 8 drewna, zależnie od udźwigu. Reszta zostaje na ziemi. Sosna odrasta po 120 s od ścięcia, jeśli drewno zostało zebrane i teren jest wolny. Stan lasu jest zapisywany lokalnie, także w trybie LAN. Po zebraniu 6 drewna naciśnij B, kliknij Obóz i ustaw zielony podgląd lewym przyciskiem myszy. Podejdź do namiotu i wciśnij F. Lena zacznie odkładać drewno do schowka.
2. Zwróć się w stronę zombie i przytrzymaj LPM lub spację. Po pierwszym ugryzieniu w kończynę masz 45 sekund na reakcję. Z piłą w plecaku otwórz N, wybierz opcję i potwierdź klawiszem E. Ugryzienie od tyłu zakaża tułów bez możliwości amputacji. Użyj bandaża (domyślnie 3). Utrata ręki spowalnia pracę i ataki. Następne ugryzienie zabija.
3. Zbieraj dalej i naciśnij Q przy namiocie. Potrzebujesz 13 drewna w schowku na trzy budynki i po 1 na każdą rację.
4. W B wybierz i postaw pole, kurnik i wędzarnię. Powtórz B dla każdej budowli. Uprawiaj pole samodzielnie albo przydziel Maję w G klawiszem 7. Zamknij panel i poczekaj na plony. Leon zaniesie mięso do magazynu. Klawisz 9 w G przełącza pracę kurnika. Wróć do G i użyj 4, później 6, by sprzedać rację za 10 kapsli. Klawisz 5 przełącza pracę Jana za 2 kapsle od racji. Kupiec ma odnawialny budżet.
5. W P wybierz 1, by przyjąć dorosłego dziedzica. Po śmierci wciśnij R. Dziedzic odzyskuje punkty rozwoju i otrzymuje +15% ruchu. Bez dziedzica zaczynasz nowy ród. Schowek, obóz, firma i rozwój konta pozostają w obu przypadkach.

## Uprawa i obóz

- **Pole** kosztuje 3 drewna. Stań przy nim i używaj E na podświetlonym rzędzie albo wciśnij X, żeby obsłużyć dowolny z pięciu rzędów myszą. Spulchnij glebę, zasiej zboże i zużyj jedną wodę z plecaka albo schowka. Nasiona są odnawialne. Zamknij panel. Po 60 sekundach wzrostu możesz zebrać 2 zboża, w dolinie 3. Zboże trafia do spichlerza. Wzrost uwzględnia czas offline.
- **Maja** przejmuje uprawę po wybraniu 7 w G albo X. Sama organizuje podlewanie. Najpierw zbiera dojrzałe rzędy, później obsiewa wolne. Kolejne 7 oddaje pole graczowi. Stare zapisy z polem dostają Maję automatycznie.
- **Obóz** otworzysz klawiszem Y przy bazie lub E przy ognisku i namiocie. E przy skrzyni przechodzi od razu do schowka. Dwie porcje zboża dają rację kaszy. Z mięsa i drewna możesz zrobić rację przy ognisku co 45 s. Zjedzenie racji daje 65 sytości. Odpoczynek za jedną rację odnawia kondycję i do 15 HP co 90 s, o ile nie ma krwawienia ani zakażenia.

## Budowa domu

Wciśnij **B**. Najedź na kartę, żeby zobaczyć model 3D. Kliknij, aby rozpocząć budowę. Mysz zmienia kierunek, kółko reguluje odległość, R obraca, LPM lub Enter zatwierdza. Shift + LPM pozwala stawiać kolejne moduły. B wraca do katalogu. Esc albo PPM anuluje. Materiały są pobierane najpierw z torby, a przy namiocie lub skrzyni także ze schowka.

1. Postaw podłogę 3 × 3 m. Kolejne podłogi wyrównują się do siatki.
2. Wskaż podłogę i wybierz ścianę, okno lub drzwi. Zmień krawędź przez R. Drzwi otwierasz i zamykasz przez E. Dach wymaga przynajmniej dwóch ścian.
3. Dodaj skrzynię, łóżko, latarnię lub studnię. E obsługuje wyposażenie. Skrzynie korzystają z jednego schowka rodu. Studnia daje jedną wodę co 30 s. Łóżko odnawia kondycję co 45 s.
4. Wybierz Rozbiórkę w B i potwierdź dwoma kliknięciami. Zwraca połowę drewna w dół do pełnej sztuki do schowka. Rozbierzesz tylko moduły i palisady. Zacznij od dachu i wyposażenia, następnie usuń ściany i podłogę.

## Walka, obrona i nawigacja

- Zombie potrzebuje 0,72 s w zasięgu, aby ugryźć. Czerwony pierścień pokazuje postęp ataku. Cofnij się, uderz albo wyceluj w napastnika i naciśnij PPM. Odepchnięcie z odległości do 2,2 m kosztuje 25 kondycji i ma 1,35 s odnowienia. W budowie PPM nadal anuluje projekt.
- Palisada zatrzymuje napastnika do ośmiu uderzeń. Podejdź do uszkodzonej sekcji i użyj E. Jedno drewno naprawia do czterech punktów. Położenie palisad i ich stan pozostają lokalne. W LAN ruchem zombie steruje gospodarz.
- Przy kilku czynnościach w jednym miejscu przełączaj je kółkiem myszy. E wykonuje podświetloną czynność. Przy skrzyniach i wrakach działa również L.
- Otwórz M, kliknij LPM na lądzie i zamknij mapę. Strzałka pokazuje następny odcinek trasy. Odległość do celu jest podana w linii prostej. PPM na mapie usuwa cel. Trasa korzysta z siatki nawigacji, która omija ściany, zamknięte drzwi i wraki.
- Esc podczas gry otwiera ustawienia czułości myszy, pola widzenia, kołysania kamery i cieni. Możesz też zapisać grę. W LAN menu nie zatrzymuje wspólnych przeciwników.

## Zdrowie i wyposażenie mieszkańców

- **E → 5** otwiera kartę mieszkańca. Przy Ninie i Adzie wybierz rozmowę kółkiem myszy. W pokazie **F4** dostajesz załadowany pistolet, amunicję, buty, kamizelkę, ostrze i leki. Wyposaż załogę przed najazdem **F6**.
- **1** zużywa bandaż i odnawia 25 HP, **2** zużywa apteczkę i odnawia 70 HP. Po ugryzieniu masz 45 sekund aktywnej gry. Zakażenie oznacza pomarańczowa kropka na mapie. **3** i ponowne **3** potwierdzają amputację ręki. Potrzebujesz piły i jednej apteczki. Zabieg kosztuje do 10 HP i spowalnia ataki. Kolejne ugryzienie po amputacji zabija. Licznik zatrzymuje się w menu i po wyjściu z gry.
- **4** przekazuje pistolet wraz z magazynkiem lub odbiera broń i naboje. **5** przekazuje do 8 nabojów z zapasu. Po wyczerpaniu amunicji NPC walczy wręcz. **6** przekazuje kamizelkę (12 zamiast 32 obrażeń od ugryzienia), **7** buty poprawiające szybkość, **8** ostrze zwiększające obrażenia do 2. Przedmioty muszą być w plecaku. Te same przyciski służą do odebrania sprzętu.
- Śmierć jest trwała. Zastępcę wybierzesz z patrolu. Przy ciele oznaczonym szarym punktem na mapie użyj **E**, żeby odzyskać sprzęt. Jeśli masz już pistolet, najpierw oddaj go innemu NPC. W LAN obrażenia od zombie dla mieszkańców oblicza host dla własnej osady. Ekwipunek mieszkańców jest lokalny.
- Test mechanik uruchom przez `godot --headless --script test_survivors.gd`.

## Start i leczenie gracza

Nowy start daje 35 sekund osłony przed atakiem. Ścinanie drzew i puste zamachy zachowują osłonę. Strzał, trafienie przeciwnika, polowanie lub odepchnięcie kończą ją wcześniej. Pozostały czas osłony trafia do zapisu. Podczas gry solo otwarte panele zatrzymują symulację. Zamknij je przez Esc. Jeśli widzisz ekran śmierci, naciśnij R. F2 pokazuje FPS, liczbę obiektów oraz czas do autozapisu. F3 przełącza cienie. Nowa gra ma włączone cienie. Starszy zapis zachowuje poprzednie ustawienie.

Na północ od centrum znajdują się trzy budynki usługowe. Wejdź od południa i naciśnij L. MED daje leki, SKL prowiant, a POL pistolet i 12 nabojów. Po 180 s można wrócić po zapasy. Z zmienia broń, R ładuje magazynek (8), LPM strzela w kierunku celownika. Strzały przyciągają dalsze zombie w świecie gospodarza. Pistolet i amunicja są osobnym wyposażeniem postaci i przepadają przy śmierci.

Piłę znajdziesz w ambulatorium (L), kupisz za 8 kapsli (K) lub wykonasz z 1 drewna i 2 złomu. Jest wielorazowa. N otwiera kartę zdrowia. Czas na decyzję jest wstrzymany w panelu. Zakażenie kończyny w grze można zatrzymać kosztem jej utraty. Każda amputacja wymaga piły. Sama piła oznacza 4 s animacji, utratę 35 HP i krwawienie. Medyk przy obozie pobiera 8 kapsli (2 s). Poza obozem można zużyć apteczkę (4 s) lub bandaż (4 s, krwawienie po zabiegu). Wymagany jest zapas czasu na cały zabieg. Esc przerywa go bez pobrania kosztu. Zombie nadal się zbliżają. Utrata kończyny jest trwała dla tej postaci.

W obozie przyciski w N pozwalają zamówić protezę za 3 złomu i 2 drewna lub opatrzenie ran za 8 kapsli. Utrata nogi spowalnia postać, utrata ręki spowalnia pracę. Proteza przywraca sprawność w symulacji. Leczenie nie usuwa zakażenia.

## Osada i rodzina

O otwiera działki. Najpierw sprzedaj kilka racji w G, dołóż drewno do schowka i odłóż kapsle na pensje. Kup kopalnię, hutę i skład (1–3), wyznacz pracowników (4–5), serwisuj urządzenia (6), wybierz ładunek (7) i włącz kontrakt (8). Klawisz 9 przekazuje metal do schowka jako złom. Działki mają stałe położenie po zakupie, widoczne na mapie. Roman wyrusza z ładunkiem w kierunku straganu. Kupiec płaci po dotarciu Romana na targ. Obóz na północy zwiększa wydobycie, brzeg pozwala hucie działać bez opału, a dolina zwiększa plony.

W panelu O użyj M do ręcznego wydobycia i H do wytopu. C kupuje zakład konserw za 5 drewna i 5 kapsli, kolejne C włącza lub wyłącza pracę Igi za 1 kapsel od puszki. R pakuje ręcznie. Jedna racja i jeden metal dają jedną konserwę w schowku. Przenieś ją do torby, żeby zjeść lub sprzedać. Na południu żyją jelenie. Polowanie daje do 3 mięsa w spiżarni. Zwierzyna odnawia się po 120 sekundach rozgrywki lub po ponownym wejściu.

Lena ścina sosny i zanosi drewno z ziemi do obozu. Maja pracuje na polu, Leon przy kurniku, Jan w wędzarni. Ola i Igor obsługują kopalnię i hutę. Nina handluje przy SKL, Ada leczy przy MED. Przy obozie nad wodą kręci się koło młyńskie, a huta działa bez opału. Północ ma pierwszeństwo przed premią brzegu. Podczas gry pracownik musi dojść do stanowiska, przepracować od około 4,74 do 9 sekund i dostarczyć partię do obozu. Składniki i wypłata schodzą przy dostawie. Brak drogi lub surowców zatrzymuje produkcję. Po wyjściu działa uproszczona symulacja offline bez sprawdzania tras. Zapis zachowuje wysłany towar Romana. Pozostali wznawiają niedokończoną pracę od początku.

P pozwala przyjąć do trójki dzieci, wybrać następcę (7), przeglądać kronikę (8) i oddać władzę dorosłemu potomkowi od 40 roku życia (9). Starsza postać traci sprawność. Rodzeństwo pozostaje w historii rodziny.

## Ekwipunek

I otwiera kartę postaci z obracanym modelem 3D (przeciągnij postać myszą). Zakładka Staty pokazuje efektywne parametry walki, ruchu i wyniki obecnego życia. Licznik pokonanych zombie działa w solo i dla gospodarza. Okno pokazuje kursor i zatrzymuje grę. Widzisz tylko posiadane rzeczy. Prawy przycisk myszy używa przedmiotu lub zakłada sprzęt. Limit 12 kg dotyczy zawartości torby. Założony sprzęt nie obciąża torby. Wybierz przedmiot i kliknij Użyj lub Załóż. Dolne pola pozwalają zdejmować wyposażenie. Przeciągnij sprzęt na model, żeby go założyć. Przeciągnij zapasy na skróty 1–4, żeby zmienić przypisanie. Przycisk nad przedmiotami sortuje je według kategorii lub masy stosu. Upuść pozostawia pakunek w świecie, Shift upuszcza cały stos. Wróć po niego klawiszem E. Zakładka Schowek pozwala przenieść materiały jednym kliknięciem. Wyrób przy namiocie lub skrzyni zużywa również brakujące składniki ze schowka.

W obu wrakach przy drodze znajdziesz złom i tkaninę. Po przeszukaniu obu otwórz Wyrób, kliknij Plecak, wybierz go w siatce i w Opisie kliknij Załóż. Udźwig wzrośnie do 24 kg. Kamizelka łagodzi obrażenia, buty wydłużają sprint, a ostrze wzmacnia siekierę. Filtr działa na skraju mapy.

Przy namiocie otwórz Schowek i kliknij Odłóż lub Pobierz. Shift przenosi cały stos. Drewno i racje są wspólne z produkcją. W zakładce Schowek liczby oznaczają plecak / obóz. K przy namiocie lub w sklepie SKL otwiera handel. Kliknij ofertę, aby kupić. PPM na przedmiocie w sklepie sprzedaje jedną sztukę. Po śmierci przepada zawartość torby i wszystkie ulepszenia noszone przez postać. Podstawowa siekiera jest stała. Nowa postać dostaje dwie wody i dwa bandaże.

## Sterowanie

| Klawisz | Działanie |
| --- | --- |
| WASD, LPM lub spacja | Ruch i atak w kierunku patrzenia w zasięgu 2,65 m |
| V | FPP ↔ TPP. Mysz obraca kamerę, kliknięcie przywraca przechwytywanie |
| Shift | Sprint z ograniczoną kondycją |
| 1 / 2 / 3 / 4 | Konfigurowalne skróty. Domyślnie woda, racja, bandaż, apteczka |
| X / Y | Rzędy na polu / menu przy obozie |
| M | Mapa. Szukaj wraków przy drodze |
| L | Przeszukaj wrak z bliska. Woda i złom odnawiają się po 120 s |
| E, B, C | Interakcja, budowanie, palisada za 3 drewna |
| F, Q, T | Włącz pracę Leny, odłóż drewno, pobierz sztukę |
| I / N | Ekwipunek, sprzęt i statystyki / zdrowie i leczenie |
| P | Ród, przyjęcie następcy, nauka i premie konta |
| G | Produkcja i sprzedaż przy obozie |
| Esc | Zamknij panel lub otwórz menu pauzy |

Otwarte panele zatrzymują lokalną symulację. Zamknij je, żeby ruszyły zegary. Wiek biologiczny rośnie o rok na 24 godziny. Doba zegara gry trwa 30 min. Na potrzeby testu punkt postaci przybywa co 90 s, konta co 300 s.

## Sieć testowa

W U gospodarz otwiera lub zamyka swój obóz klawiszem 1. Gość wybiera 1, aby dołączyć bez dodatkowej akceptacji. Otwarty namiot LAN widać na mapie. W promieniu 5 m od niego klawisz 2 zmienia wystawiany towar z własnego schowka. Dostępne są drewno, racje, apteczki, ostrza i konserwy. Wybierz Zamknięte, aby wstrzymać sprzedaż. Klawisze 3–9 kupują jedną sztukę od gracza. Wybór interesu i członkostwo dotyczą bieżącej sesji. Medyk i kowal są sprzedawcami specjalistycznego towaru. Bezpośrednie usługi między graczami pozostają poza prototypem.

Na dwóch komputerach w zaufanej sieci lokalnej uruchom tę samą wersję. Gospodarz wciska F7 (UDP 27841). Gość kopiuje sam adres IP gospodarza i w grze wciska J. F9 rozłącza. Panele muszą być zamknięte. Do 8 osób widzi nawzajem swoje niebieskie postacie i ich zniknięcie po śmierci. Gospodarz steruje wspólnymi zombie, ich zdrowiem i przyjmuje trafienia. Po rozłączeniu wracają lokalne zombie. Poza transakcjami i widokiem otwartego namiotu ekwipunek, obrażenia gracza, budowa, NPC, zapasy, czas i produkcja pozostają lokalne. Zapisy stron są niezależne. Awaria połączenia podczas rozliczenia może rozdzielić płatność i dostawę. Panele nie zatrzymują przeciwników innych graczy. Brak uwierzytelnienia. Nie wystawiaj portu w internecie.

## Zapis i ograniczenia

Gra czyta także starsze zapisy. Przed aktualizacją zachowaj kopię user://camp-v1.json, bo po zapisaniu starszy prototyp nie odczyta nowego formatu. Zapis w tle co 10 s gry, przy interakcjach i zwykłym zamknięciu. Po powrocie gra oblicza starzenie, punkty i ograniczoną produkcję według lokalnego zegara. Lena offline dodaje średnio 1 drewno na 10 s do 100 sztuk. Następnie produkcja rozlicza zapas. Nie ma walki, głodu ani postępu infekcji poza grą. Po śmierci czas rodu czeka na R. Przeciwnicy i kurs Leny resetują się przy uruchomieniu. Stan wysyłek z działek jest zapisywany.

Postać i zombie uwzględniają ściany domów oraz wraki. Część dekoracji nadal nie ma kolizji. W ciasnych miejscach kamera TPP zbliża się do oczu postaci. B otwiera wybór budynku, R obraca, LPM lub Enter zatwierdza, PPM albo Esc anuluje. C otwiera podgląd palisady. Przy namiocie budowa korzysta również z drewna ze schowka. Jeden obóz, jedno pole, jeden kurnik i jedna wędzarnia na zapis. Palisady można powtarzać. Opiekun dziecka to status. Rany obejmują lewą rękę, lewą nogę i tułów. Brak trwałego serwera MMO.

## Dalszy kierunek

- Serwer zarządzający wspólnym stanem, czasem i prawami dostępu. Otwarte osady, działki graczy, przedsiębiorstwa, sklepy i transport między osadami.
- Region z niewyczerpywalnymi zasobami o różnej wydajności. Las, czarnoziem, kopalnie i energia rzeczna.
- Dowolna zabudowa, profesje NPC, pełne łańcuchy produkcji i możliwość gry solo.
- Genealogia, choroby, protezy, hordy i obrona osad.

## Test

Test walki, obrony, interakcji i menu uruchom przez `godot --headless --script test_survival.gd`. Tryb bez okna pomija odtwarzanie efektów dźwiękowych. Pozostałe testy to `godot --headless --script test_homestead.gd`, `godot --headless --script test_housing.gd` oraz `godot --headless --script test_pack_controls.gd`.

Test rozmów uruchom przez `godot --headless --script test_talk.gd`. Test dostaw, blokady drogi, wypłat i zbierania zapasów uruchom przez `godot --headless --script test_delivery.gd`.

Sprawdź też `godot --headless --script test_village.gd`, `godot --headless --script test_showcase.gd` i `godot --headless --script test_forest.gd`. Test wymiany uruchom w dwóch terminalach jak test LAN poniżej, zamieniając nazwę skryptu na `test_trade.gd`.

Zakupy, sprzedaż, budowę i zamach sprawdza `godot --headless --script test_shop.gd --quit-after 60`.

Test startu trwa 100 sekund. Uruchom `godot --headless --script test_start.gd --max-fps 60`. Testuje autozapisy, śmierć i odrodzenie. Test dzielnicy i kontraktów uruchom przez `godot --headless --script test_district.gd --quit-after 60`.

Test LAN w dwóch terminalach uruchom kolejno przez `godot --headless --script test_lan.gd -- host` i w ciągu sekundy `godot --headless --script test_lan.gd`.

Test ekwipunku uruchom przez `godot --headless --script test_inventory.gd --quit-after 60`.

Uruchom w katalogu projektu `godot --headless --script test.gd --quit-after 60`. Test korzysta z osobnego zapisu. Sprawdź obecność PASS oraz brak błędów skryptów.
