# Dorzecze • gra-zombie

Pierwszy prototyp 3D dla jednego gracza. W lesie zbierasz drewno, rozbijasz obóz i przydzielasz Lenie pracę. Cel próby to zgromadzenie 10 sztuk drewna w schowku i przetrwanie spotkania z zombie.

## Uruchomienie

Pobierz repozytorium przez Code → Download ZIP i rozpakuj. W Godot 4.8 Standard wybierz Importuj, wskaż project.godot i naciśnij F5. Gra startuje od razu. Pomarańczowa postać to ty, turkusowa to Lena. Kamera z góry jest tymczasowa.

| Klawisz | Działanie |
| --- | --- |
| WASD | Poruszanie się |
| E | Przytrzymaj przy drzewie. Już na starcie jesteś w zasięgu sosny po lewej |
| B | Wydaj 6 drewna na jedyny obóz |
| F | Przy obozie włącz lub zatrzymaj pracę Leny. Sama przenosi drewno z najbliższego drzewa |
| Q / T | Przy obozie odłóż całe drewno / pobierz jedną sztukę |
| Spacja | Przytrzymaj, aby atakować najbliższego zombie w promieniu 2,55 m |
| X | Po ugryzieniu w ciągu 18 sekund poświęć rękę. Spowalnia to ataki i zbieranie. Następne ugryzienie zabija |
| R | Po śmierci zacznij nową postacią z pustym plecakiem |

## Zapis i ograniczenia

Lokalny zapis user://camp-v1.json obejmuje obóz, przydział pracy, schowek, pozycję i stan gracza. Gra zapisuje zmiany przy interakcjach, dostawach, ugryzieniu, śmierci i zwykłym zamknięciu okna. Przeciwnicy i niedokończona dostawa resetują się przy uruchomieniu. Usuń plik przy zamkniętej grze, aby zresetować świat.

Scena testowa ma 52 × 52 m. Drzewa, samochody i namiot są dekoracjami bez kolizji. Zombie atakują gracza. Lena porusza się wprost do celu. Symulacja działa przy uruchomionej grze.

## Kierunek projektu

- Survival FPP/TPP, wolne hordy, rany poszczególnych części ciała i protezy.
- Śmierć postaci, wspólny schowek, drzewko konta. Rody z genealogią i starzeniem offline. Dziedzic przejmuje pełną pulę punktów i trwały bonus.
- Niewyczerpywalne zasoby o wydajności zależnej od terenu. Las zapewnia drewno i zwierzynę, czarnoziem plony, rzeka energię.
- Następna pętla do prototypowania obejmuje pole, zbiory, magazyn i żywienie mieszkańców. Później hodowla, wędzarnia i konserwy. Gracz może obsłużyć cały łańcuch sam lub przydzielać zadania NPC.
- Otwarty nabór do osad, działki prywatne i przemysłowe, firmy, kontrakty i konwoje. Walutą są kapsle.
- Docelowo świat serwerowy 24/7. Przed multiplayerem przenieść symulację, zegar, kontrolę własności i zapis na serwer.

## Testy

Uruchom w katalogu projektu `godot --headless --script test.gd`. Test korzysta z osobnego zapisu. Sprawdza koszt obozu, pracę NPC, schowek, zakażenie, utratę ręki, śmierć i odczyt stanu.
