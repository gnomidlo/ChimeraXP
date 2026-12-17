> **Globalna taktyka (beta.48):** Ochrona, Wspólny cel ataku, Dołączanie do walki i Doktryny działają niezależnie od siebie i od profilu wyprawy. `/exp druzyna on|off` zmienia globalny cel. `/exp taktyka off` wyłącza wszystkie funkcje taktyki; `/exp stop` zatrzymuje wyprawę. Rozłączenie wyłącza automatyczne działania.

# ChimeraXP — wyprawy, role drużyny i auto-zarobek

**0.7.0-beta.55** dla Mudleta i oficjalnej Chimery **5.x**. Górna belka łączy patrol ChimeraXP z taktyką wywodzącą się z Tacticus NG beta.15. Wtyczka współpracuje z ChimeraVIP i może działać samodzielnie.

## Aktualizacja przez Mudlet

W profilu z zainstalowanym aktualizatorem wpisz `/exp aktualizuj`. Po pobraniu wydania wykonaj `/przeladuj` i sprawdź wersję przez `/exp status`.

Aktualizator 1.2 pobiera manifest i plik z tego samego commita oraz sprawdza SHA-256 przed instalacją. Aby wymienić wcześniejszy aktualizator, usuń pakiet `ChimeraXP` w Menedżerze pakietów Mudleta i zaimportuj poniższy XML. Wtyczka i jej ustawienia w katalogu profilu zostają zachowane.

Przy pierwszej instalacji w profilu z oficjalną Chimerą 5.x wpisz w Mudlecie:

```lua
lua installPackage("https://raw.githubusercontent.com/gnomidlo/ChimeraXP/main/packages/ChimeraXP.xml")
```

## Instalacja z ZIP-a

Rozpakuj cały ZIP, uruchom `install.cmd` i wybierz katalog profilu Mudleta. Po instalacji wpisz `/przeladuj`. W `/exp status` sprawdź wersję. W profilu korzystającym z instancji zapisz schronienie poleceniem `/exp bezpieczna` w docelowym pokoju, aby przypisać konkretną instancję.

Instalator Windows chroni nowszą wersję przed podmianą przez starszy ZIP. Jeśli chcesz świadomie przywrócić starsze wydanie, uruchom `install.cmd -AllowDowngrade` z rozpakowanego ZIP-a. Instalator zapisze kopię dotychczasowej wersji w `ChimeraXP/backups` w profilu Mudleta.

## Wieża — Kręgi Shoona (beta.42)

W komnacie wejściowej piętra kliknij ▶ na górnym pasku lub wpisz `/exp start` (ew. `/exp wieza start`). W Kręgach Shoona wspólne przyciski i komendy start/pauza/wznow/stop sterują Wieżą, a poza nimi klasycznym EXP. Moduł sam wysyła `ob mozaike` i uruchamia eksplorację **dopiero po potwierdzeniu mozaiki powrotnej**. Nie wymaga konkretnej nazwy pokoju. Komnata startowa ma trwały błękitny kolor pokoju w mapperze. Zbieranie uruchamia się tylko w pokojach, w których wystąpiło spotkanie z wrogami lub potwierdzona walka/zabicie; puste korytarze są pomijane. Moduł sam odkrywa pomieszczenia, walczy z NPC o relacji `hostile` lub `neutral`, zbiera wybrane łupy i zatrzymuje się **na aktywnej mozaice wyjściowej**. Domyślnie kończy na mozaice. Włącz `/exp wieza auto on` przed startem, aby samodzielnie przechodził na kolejne piętra po weryfikacji aktywnej mozaiki, HP i nowego wejścia. `/exp wieza auto off` przywraca tryb ręczny.

W menu **Taktyka** przełącznik **Wspólny cel ataku** steruje jednym globalnym ustawieniem — również w Wieży, w klasycznym EXP i w ręcznej walce. Komenda `/exp druzyna on|off` zmienia to samo ustawienie.

Punkty za pojedyncze pokonane istoty (komunikat o bladej iskrze) są doliczane do nagrody za ukończenie piętra, z osobnym rozbiciem w raportach. Punkty Kręgów przyznane przez serwer są zapisywane (poziom, zdobyte, łącznie) i pokazywane na zakończenie piętra. Komendy: `/exp wieza punkty`, `/exp wieza historia`; informacja o rozjarzeniu mozaiki jest osobnym statusem gotowości, z opcjonalnym automatycznym awansem. `/exp wieza sesja` pokazuje wyniki pięter i sumę przyznanych punktów w bieżącej sesji.\n\nSterowanie: `/exp wieza status`, `/exp wieza pauza`, `/exp wieza wznow`, `/exp wieza stop`. Lista zbieranych przedmiotów: `/exp wieza lup lista`, `/exp wieza lup dodaj szkatulki`, `/exp wieza lup usun kamienie`. Oficjalne `/zbieranie` musi być wyłączone. Zobacz [instrukcję i ograniczenia Wieży](docs/TOWER.md).

## Bezpieczeństwo wyprawy

Patrol wybiera jeden krok mapy i ponownie ocenia pokój. W pokoju z nadmiarem celów EXP, unikanym NPC lub zastaną cudzą walką patrol pomija atak i idzie do następnego punktu. Przez zajęte pokoje może przechodzić w obu kierunkach, także podczas walki. Z dołu z jednym wyjściem wraca nim również wtedy, gdy dalsza droga jest jeszcze nieznana. Każdy krok sprawdza po dotarciu. Spadek HP uruchamia powrót i regenerację.

Komunikat „Ciemne miejsce.”, zgaśnięcie lampy lub zanik wyjść GMCP zmienia cel na powrót i zatrzymanie. Wyprawa anuluje handel, łupy i kolejne ataki. W ciemności XP wykonuje pojedynczy krok po aktualnym potwierdzonym wyjściu lub po przejściu sprawdzonym wcześniej w tym kierunku w tej sesji. Gdy brakuje potwierdzenia, pojawia się alarm. Po powrocie przywróć widoczność i uruchom wyprawę ręcznie.

Ręczny ruch oddaje graczowi sterowanie. Patrol wraca po potwierdzeniu pokoju, danych o istotach i trzech sekundach od ostatniego ręcznego kroku. Jawna pauza wymaga `/exp wznow`. Włączona ochrona może osłaniać drużynę w potwierdzonej walce także podczas pauzy, ruchu i odwrotu. Ręczne rozkazy mają pierwszeństwo na odpowiednim kanale.

Po uruchomieniu skryptów patrol i taktyka są wyłączone. Wydanie ma testy automatyczne Lua 5.1/5.4; zachowanie serwerowych komend i wygląd Qt/Geyser wymagają jeszcze próby w działającym Mudlecie.

## Sytuacje awaryjne: wielu napastnikow (beta.30)

Obrona wykorzystuje dostepny snapshot Group.State, jesli sklad druzyny nie zmienil sie po wejsciu do pokoju; jednoczesnie sprawdza, czy dane istot i relacje walki pochodza z biezacej lokacji. Przy 5+ napastnikach i HP <= 85% zwieksza czujnosc, a przy HP <= 65% podnosi priorytet ratunku. Rozkaz oslonienia dowodcy po ID nie wybiera konkretnego wroga, wiec potwierdzenie czeka na przeniesienie *dowolnego* dotychczasowego napastnika. Jesli bezpieczna osłona zbiorowa nie jest mozliwa, sprobuje indywidualnych zaslon w granicach limitow i cooldownow.

## Obrona 3.0 — jeden planner, cztery role (beta.33)

W nowej Obronie wybierasz jedynie role **Obronca** (przejmuje napastnikow), **Asekurant** (ratuje zagrozonych), **Zrownowazony** (domyslna) albo **Chroniony** (postac o priorytetowej ochronie, nieprzejmujaca nowych napastnikow). Rol nie laczymy z dawnymi zadaniami `Chroń mnie / Chroń osobe / Rezerwa`. Wszystkie decyzje defensywne podejmuje pojedynczy planner na podstawie stanu GMCP, dynamiki HP, limitow i odnowien manewrow. Nadal mozesz wlaczyc i wylaczyc ochrone globalnie i dla kazdej postaci, a zaawansowane ustawienia HP i liczby przeciwnikow sa zachowane.

Dawne role sa automatycznie migrowane; zadania nie sa ukrywane, tylko usuwane z zapisu. Stara Rezerwa jest domyslnie wylaczana.

Od wersji **0.7.0-beta.55** ChimeraXP automatycznie zapamiętuje rolę, udział w ochronie, próg HP i limit przeciwników po **pełnym imieniu i rodzaju postaci**. Po ponownym przywołaniu pachołka lub przelogowaniu gracza ustawienia wracają przy nowym ID GMCP. Wielkość liter i nadmiarowe spacje nie mają znaczenia. Gracz i pachołek o tym samym imieniu mają osobne ustawienia.

Profile zapisane we wcześniejszych wersjach przechodzą do pamięci imion, o ile da się je jednoznacznie przypisać. Przy dwóch graczach lub dwóch pachołkach o tym samym imieniu wybór dotyczy tylko danego ID. Gdy imię znów będzie jednoznaczne, wybierz rolę ponownie, żeby zapamiętać ją na przyszłość. Pamięć roli działa również przy więcej niż dwóch pachołkach. Przypisanie do P1/P2 pozostaje osobną decyzją.

Menu postaci ma cztery role na jednej stronie. Stan ochrony odczytasz z napisu **Ochrona wł.** lub **Ochrona wył.** Kliknięcie w okno gry poza ramką zamyka rozwijane menu. **Automatyka pozostaje wyłączona po ponownym połączeniu**, nawet jeśli role zostały zapisane.

## Obrona — kiedy nic nie planuje (beta.32)

Jesli pasek pokazuje zagrozenie, ale zaslony nie zostaja wykonane, wpisz `/exp taktyka status`. Raport zawiera teraz liczbe rzeczywistych **nadchodzacych atakow wedlug Combat.State**, stan rozpoznania obu NPC, role i zadania; wyjasnia np. nieobecny albo niedopasowany obiekt, inny cel ochrony, brak napastnikow w GMCP, limit obciazenia czy odnowienie. Samo `gotowa` nie bylo weryfikacja, ze mozna utworzyc plan. Przy zagrozeniu dowodcy na HP <=55% bezpieczny wojownik nie zostanie pominięty tylko z powodu dawnego zadania ochrony innej osoby. `Rezerwa`, `Wsperaj mój cel` i rola Wsparcie nadal nie sa samowolnie aktywowane.

## Obrona — ratowanie pachołków (beta.31)

Jeżeli pierwszy pachołek pełni automatycznie zadanie ochrony lidera, stan zagrożenia (ostrzeżenie lub alarm) znosi dotychczasową blokadę zasłaniania go przez dowódcę. To ważne przy jego HP około 50%, które wcześniej błędnie uznawano za wystarczająco wysokie do zakazu interwencji. Przed wykonaniem ratunku nadal sprawdzany jest próg HP osoby zasłaniającej i jej maksymalna liczba napastników. Gdy automatyka odmawia zasłony, `/exp taktyka status` podaje powody odrębnie dla potencjalnych ratowników; sam komunikat o czerwonym alarmie nie oznacza, że wykonanie manewru jest bezpieczne.

## Obrona 2.0 (beta.29)

- Obserwuje każdą postać z GMCP, łącznie z procentowym HP i tempem jego spadania. Jeden potężny przeciwnik może wymagać ratunku szybciej niż trzech słabych.
- Ratunek ma pierwszeństwo przed zwykłym wyrównaniem obciążenia, ale ratownik nie może przekroczyć limitu napastników, spaść poniżej własnego progu HP ani być sam w stanie krytycznym.
- Gdy prowadzimy drużynę, preferujemy zwykłe rozkazy `rozkaz ID zaslonic ciebie`, `rozkaz ID zaslonic CEL` oraz `rozkaz ID zaatakowac WROG` ze względu na premie bojowe. Zbiorowe rozkazy zachowują dotychczasowe warunki bezpieczeństwa. Bez przywództwa pachołki otrzymują natywne `parozkaz`. Odnowienie szyku dotyczy wykonawcy; bez komunikatu gotowości obowiązuje awaryjny lokalny odstęp 15 s. Potwierdzanie przez GMCP pozostaje niezależne od cooldownu.
- 15 sekund odnowienia manewru dotyczy wyłącznie wykonawcy, a nie dowódcy wydającego rozkaz. Wcześniejszy komunikat gotowości kończy cooldown. Komendy ataku nie nakładają cooldownu osłon.
- Przy zagrożeniu alarm zajmuje miejsce zegara. Kliknij alarm dotyczący członka drużyny, aby otworzyć **Taktykę** i sprawdzić, co robi Ochrona.

## 0.7.0-beta.7 — szybsza koncentracja drużyny

- Koncentracja ma pierwszeństwo przed zwykłym równoważeniem osłon, aby rutynowa osłona nie zajmowała najpierw wspólnego odstępu rozkazów. Pilna i priorytetowa ochrona nadal wygrywa.
- Nowe ID pachołka wprowadza tylko 1 s stabilizacji celu zamiast 15 s; zachowujemy istniejące ręczne blokady i odstępy po wysłanych poleceniach. Blokada osłon pozostaje niezależna.
- Kontrola po GMCP i co 0,5 s pozostaje aktywna przez całą walkę. Rozkaz drużynowy jest ponawiany najwcześniej po 15 s, tylko jeśli cele nadal się różnią lub ktoś nie atakuje. Po włączeniu AUTO nadal obowiązuje początkowa bariera 5 s i komplet świeżych danych.
- Gdy nikt nie wykonuje manewru, `/exp taktyka status` i menu Taktyka wskazują osoby bez wspólnego celu oraz blokadę rozkazów, wymagane ustawienia lub brak przywództwa.
- Regresje odtwarzają oba zrzuty GMCP użytkownika: wspólny cel całej drużyny oraz bezczynną Chasstanę. Sprawdzają zmianę ID, regularną kontrolę bez nowego zdarzenia GMCP w chwili upływu cooldownu i pierwszeństwo pilnej ochrony.

## 0.7.0-beta.6 — wspólny atak i wycofanie

- Przy włączonych AUTO, Rozkazach graczom i Rozkazach zbiorowych lider wydaje `rozkaz druzynie zaatakowac ID` również wtedy, gdy ktoś jeszcze nie atakuje. Cel to aktualny wrogi NPC atakowany przez lidera. Odstęp rozkazów drużynie: 15 s. Zgodny cel wszystkich kończy ponawianie.
- Samo niskie HP, ogłuszenie lub rzucanie czaru członka nie blokuje rozkazu koncentracji całej drużyny. Pozostają wymagane świeże GMCP, obecność, zgoda na automatykę i brak rezerwy/ręcznej blokady. Osłony mają pierwszeństwo.
- Wycofanie `wycofaj sie za ID` ma pełne 15 s od próby; komunikat gotowości zasłony nie skraca tej blokady. Nieudana próba nadal zużywa odstęp.
- Odbiorca wycofania musi mieć co najmniej 70% HP lub wyższy próg swojego profilu, nie być Supportem, ogłuszonym, rzucającym czar ani pachołkiem w rezerwie lub z wyłączonym udziałem. Nadal sprawdzany jest limit po przejęciu wszystkich napastników.
- HUD i ustawienia zachowane. Testy obejmują bezczynnych członków, zgodne cele, odnowienie, STOP, zdrowie i role odbiorców.

## 0.7.0-beta.10 — kolejność celów i odpoczynek po odmowie ruchu

- Cele wybierane są według kolejności wpisów NPC, nie kolejności Entities. Wszystkie dostępne gobliny poprzedzają goblinki, a te smoki. Przy nakładających się fragmentach nazw wygrywa najdłuższy pasujący wpis (goblinka nie trafia do kategorii goblin). Trwająca walka nie jest przerywana, a unikanie NPC i limity nadal obowiązują.
- Komunikat `Jestes tak zmeczona/zmeczony, ze nie mozesz isc w tym kierunku.` podczas własnego ruchu wstrzymuje patrol, ucieczkę, awaryjny odwrót i przejście handlowe. Siły są liczone jako `100 − Char.Vitals.fatigue`.
- Wznowienie wymaga nowego odczytu Vitals po odmowie oraz minimum 30% sił poza walką albo 10% w walce. Jest też minimalne 2 s oczekiwania; brak danych nie pozwala ruszyć. Próg jest oceniany ponownie przy zmianie walki.
- Odmowa ze zmęczenia nie zużywa limitu niepotwierdzonych prób. Zachowujemy kierunek awaryjnego/handlowego kroku i cel zwykłego chodzika. STOP i pauza anulują oczekiwanie, a późniejsze GMCP nie uruchamia automatu.

## Górna belka

**Dowódca** ma dwa stałe wiersze. Po lewej widać fazę wyprawy i czas, a w Kręgach Shoona zamiast czasu pojawia się piętro. Obok znajduje się nazwa expowiska. Pod nią pojawiają się bieżące decyzje, ostrzeżenia i powód odwrotu.

| Kliknij | Co znajdziesz |
|---|---|
| Fazę, zegar lub piętro | **Sesja** pokazuje czas, zdobyte XP i ostatnie zdarzenia. W Wieży masz dostęp do jej statusu i punktów sesji. |
| Nazwę terenu | Trzy najbliższe osiągalne tereny, koszt dojścia i osobny przełącznik zarobku. „Wszystkie expowiska…” otwiera pełną listę. Zmiana terenu wymaga zatrzymania wyprawy. Zarobek możesz zmienić także w pauzie. W Kręgach Shoona przycisk otwiera menu **Wieża**. |
| **Drużyna** | Skład, role, udział poszczególnych postaci w automatyce, progi HP i limity przeciwników. |
| **Taktyka** | Automatyczna ochrona, ochrona innych graczy, wspólna zasłona drużyny, zasłona kilku wrogów, wycofanie za sojusznika, wspólny cel ataku, dołączanie do walki i doktryny. |
| **⋯** | Skróty do menu oraz **Ustawienia** wyprawy, w tym cele, schronienie, progi powrotu, łupy, handel i mapowanie. |

Zielona tarcza z zaznaczeniem oznacza aktywną ochronę, szara oznacza wyłączoną. Kliknięcie **Taktyki** otwiera menu. Miętowe pole z haczykiem oznacza opcję włączoną, a puste pole z szarym obramowaniem oznacza wyłączoną. Kliknięcie w dowolne miejsce wiersza zmienia stan opcji. Wycofanie za sojusznika jest manewrem w szyku. Powrót do schronienia skonfigurujesz osobno w **⋯ → Ustawienia → Schronienie i powrót**.

**▶** rozpoczyna lub wznawia wyprawę. **Ⅱ** wstrzymuje patrol i licznik czasu. **■ Stop** kończy wyprawę i zachowuje stan niezależnej ochrony. Na postoju widać wybrany teren. Nowy start zeruje licznik.

Podczas walki alarm „Uzzarna 38% HP · brak osłony” pojawia się pod nazwą terenu. Zegar i faza pozostają widoczne. Kliknięcie alarmu HP otwiera Taktykę, a komunikatu o odwrocie lub ciemności otwiera Sesję. Pełny tekst skróconego komunikatu zobaczysz po najechaniu kursorem. HP całej drużyny pozostaje w oknie Kondycji.

Domyślna wysokość belki wynosi 64 px. Opcja **⋯ → Ustawienia → Kompaktowa belka** zmniejsza ją do 44 px i zachowuje oba wiersze. Profil pamięta wybór. W oknie węższym niż 540 px przyciski przechodzą pod informacje, zajmując dodatkowe 36 px.

## Instalacja i aktualizacja

Z rozpakowanego wydania uruchom `install.cmd`, wybierz katalog profilu Mudleta, a następnie w Mudlecie wykonaj `/przeladuj`.

Zachowano jednoplikowy format instalacji. Kod z `src/chimeraxp/` jest łączony przez `build.py` w samowystarczalny `plugins/chimera_autoexp/init.lua`; instalator nie musi pobierać dodatkowych modułów. `manifest.json` zawiera SHA-256 tego pliku.

Przed migracją:

1. Zatrzymaj `/exp stop` oraz `/tng off` i wykonaj kopię profilu Mudleta.
2. Wyłącz stary instalator XML AutoExp. Wyłącz oddzielną wtyczkę Tacticus NG, przenosząc jej katalog poza `chimera_wtyczki`; pozostaw zapisane ustawienia. Samo zamknięcie okna nie wyłącza wtyczki.
3. Zainstaluj ChimeraXP powyższą komendą lub lokalnym instalatorem i wykonaj `/przeladuj`.
4. Sprawdź role w menu **Drużyna**, profil terenu, schronienie i ustawienia handlu. Dopiero potem włącz wybrane automaty.

Nie usuwamy automatycznie obcych katalogów ani poprzednich ustawień. Aktywny stary Tacticus blokuje uruchomienie nowej automatyki. Ustawienia Tacticus NG są kopiowane do konfiguracji ChimeraXP tylko przy pierwszym uruchomieniu, jeżeli oficjalny magazyn udostępnia poprzedni zapis. Stan AUTO nie jest importowany.

## Polecenia

| Polecenie | Działanie |
|---|---|
| `/exp` | Expowiska w rozwijanym HUD-zie; panel tekstowy bez Geyser |
| `/exp start`, `/exp pauza`, `/exp wznow` | Sterowanie wyprawą |
| `/exp stop` | Zatrzymanie wyprawy lub anulowanie weryfikacji wejścia do Wieży. Ochrona działa niezależnie. |
| `/exp taktyka on`, `/exp taktyka off` | Osobne sterowanie taktyką; również podczas gry ręcznej |
| `/exp rola ID obronca` | Rola obecnej postaci. Dostępne są `obronca`, `asekurant`, `zrownowazony` i `chroniony` |
| `/exp hud on`, `/exp hud off` | Widoczność paska; ukrycie nie zatrzymuje automatyki |
| `/exp hud diagnoza` | Wybrany układ i wysokość belki, wymiary obszaru gry oraz górnego marginesu |
| `/exp okno reset` | Przywrócenie HUD-u i menu expowisk |
| `/exp status`, `/exp log`, `/exp glosnosc quiet` | Stan, historia i poziom komunikatów |
| `/exp mapuj NAZWA`, ponownie `/exp mapuj NAZWA` | Rozpoczęcie/zakończenie zapisu trasy terenu |
| `/exp wybierz NAZWA` | Wybór zatrzymanego profilu |
| `/exp cel TEKST`, `/exp unikaj TEKST` | Cele i unikane NPC; warianty `cel-`, `unikaj-` usuwają wpis |
| `/exp bezpieczna`, `/exp hp ODWROT POWROT` | Schronienie i progi HP |
| `/exp zarobek wlacz`, `/exp zarobek wylacz` | Auto-zarobek wybranego terenu |
| `/exp lup dodaj TEKST`, `/exp lup usun TEKST` | Lista łupów profilu |
| `/exp zarobek prog 75`, `/exp zarobek tempo 0.7` | Obciążenie i odstęp komend handlu |
| `/exp zarobek trasa` | Sprawdzenie trasy bez ruchu i sprzedaży |
| `/exp zarobek kurs` | Rzeczywisty jednorazowy kurs handlowy, nie symulacja |
| `/exp test` | Podgląd najbliższej decyzji bez wysyłania komendy |
| `/exp aktualizuj` | Sprawdzenie aktualizacji przez bootstrap |

Dotychczasowe komendy patrolu, importu i diagnostyki pozostają dostępne. Stare położenie i rozmiar pływającego okna `geyser_ui` nie mają zastosowania do nowego górnego paska.

## Zasłony i rozkazy

Planer korzysta ze spójnego obrazu GMCP: lokacja, jednostki, drużyna i walka. Własne HP jest konserwatywnym odczytem z dostępnych źródeł. Brak danych lub walka spoza zakresu PvE wstrzymuje manewry.

Przebudowany wykonawca:

- niezależnie potwierdza własny manewr i rozkaz: do jednej oczekującej próby w każdym kanale; nie czeka z własną osłoną/wycofaniem na wynik rozkazu ani odwrotnie; rezerwuje możliwy przyrost napastników, aby zachować limity obciążenia;
- oddziela wysłanie, potwierdzenie w GMCP i brak wyniku;
- zachowuje lokalne odstępy manewrów i ograniczenie odwracania świeżego przydziału;
- odrzuca wyłączonych Supportów jako automatycznie wybierany punkt odniesienia dla tanka;
- oddaje kanał postaci po ręcznym manewrze; ręczny rozkaz pachołka wstrzymuje odpowiednie działanie na 15 s, bez wyłączania jego automatyki;
- rozkazy graczom uzależnia od prowadzenia; rozkazy zbiorowe są domyślnie wyłączone;
- po rozłączeniu wyłącza funkcje taktyki; jawnie włączone ustawienia globalne są zachowywane przy przeładowaniu w trakcie sesji.

Pachołki z zadaniem Automatycznie wyrównują swój cel do aktualnego wrogiego celu postaci, jeżeli już walczą z innym przeciwnikiem. Ochrona i osłony mają wyższy priorytet. Ręczny rozkaz ataku chwilowo wstrzymuje zmianę celu danego pachołka, ale pozostawia możliwość osłony; ręczna osłona nie blokuje wsparcia celu. Gdy adresata nie da się ustalić, przerwa obejmuje oba pachołki. Rozkazy dotyczące ekwipunku lub stanu nie wyłączają automatyki. Wspólny atak całej drużyny wymaga prowadzenia i globalnego przełącznika „Wspólny cel ataku”; nie wymaga ochrony ani wspólnej zasłony i obejmuje także bezczynnych członków drużyny.

„Wycofanie w szyku” to manewr w bieżącej lokacji, a „powrót do schronienia” to osobna operacja ruchu XP. Rola nie jest pomiarem pancerza ani obrażeń. Zasady nadal opierają się na procentach HP, liczbie napastników i zadeklarowanej polityce; szczegóły i ograniczenia opisuje [projekt reworku](docs/REWORK.md).

## Współpraca z oficjalną Chimerą i ChimeraVIP

Przed startem i wznowieniem oraz podczas ewaluacji patrolu sprawdzane są znane konflikty: stary Tacticus, oficjalny bot, autopościg, autowsparcie, hooki przed/po ruchu i po walce. Zbieranie oficjalne blokuje profil, który sam zbiera łupy w trybie zarobkowym. Ustawień oficjalnej paczki nie przełączamy potajemnie.

Przycisk **Stop** zatrzymuje wyprawę i jej ruch. Nie cofa polecenia już wysłanego do serwera ani nie zatrzymuje obcego skryptu lub serwerowej automatyki. Przy konflikcie właścicieli górnego marginesu HUD oddaje przestrzeń, pauzuje patrol, wyłącza taktykę i zachowuje margines innego dodatku.

**Zbieranie łupów:** po policzeniu ciał automat wysyła kolejno `wez KATEGORIA` dla całej listy łupów (podnoszenie z ziemi), następnie zbiera z ponumerowanych ciał. Przy zerowej liczbie ciał pozostaje samo podnoszenie z ziemi. Cała lista poleceń zbierania z ziemi i ciał oraz odkładania uszkodzonych przedmiotów jest wysyłana od razu, kolejno przez `ctx:send`, bez przerw na każde polecenie. Zachowujemy pojedyncze okno synchronizacji obciążenia przed ruchem lub handlem. Walka i alarm HP nadal mają pierwszeństwo, ale komend już przekazanych serwerowi nie można cofnąć. Tempo handlu dotyczy sprzedaży i banku, nie zbierania.

**Ciągły patrol:** po obiegu natychmiast wybiera kolejny osiągalny pokój. `/exp odnowa` daje pierwszeństwo pokojom po upływie ustawionego czasu i określa kwarantannę niebezpiecznych pomieszczeń, a nie wymusza czekania na całą trasę. Jeżeli nie ma innego dostępnego pokoju, nadal czeka lub sygnalizuje problem z trasą.

**Auto-zarobek:** sprzedaż używa listy łupów aktywnego profilu. Dla `bronie`, `zbroje`, `kamienie` wysyła kolejno `sprzedaj bronie`, `sprzedaj zbroje`, `sprzedaj kamienie`, z ustawionym odstępem. Sprzedaż obejmuje niesione przedmioty tych kategorii. Po ostatniej komendzie kurs prowadzi do banku; pusta lista nie rozpoczyna kursu.

## Rozwój i sprawdzenie

```text
python build.py
python build.py --check
python tests/run.py
python -m unittest discover -s tests -p "test_*.py" -v
```

`tests/run.py` używa Lupa dla Lua 5.1 i 5.4; bez Lupa może użyć systemowego Lua. Testy nie łączą się z MUD-em. Obejmują istniejące scenariusze patrolu i handlu oraz nowe role, współpracę taktyki, STOP z GUI/API/CLI, odmowy, tożsamość, nową instancję lokacji, czas działania, ekonomię profili, geometrię i cykl życia HUD-u.

Źródła modułów: `engine.lua`, `tactics_model.lua`, `tactics.lua`, `integration.lua`, `hud_bar.lua`, `hud.lua`, `init.lua`. Edytuj źródła i przebuduj wygenerowany plik przed commitem.

Poprzednia dokumentacja interfejsu beta.2 została zachowana w [archiwum](docs/LEGACY_BETA2.md). Nie opisuje obecnego górnego HUD-u.
