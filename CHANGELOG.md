## 0.7.0-beta.55 — Taktyka i pamięć ról

- W menu **Taktyka drużyny** osiem okrągłych ikon zastąpiono zaokrąglonymi polami. Włączoną opcję rozpoznasz po ciemnym haczyku na miętowym tle. Nadal można kliknąć cały wiersz.
- Pachołki po przywołaniu i gracze po przelogowaniu odzyskują rolę, udział w ochronie, próg HP i limit przeciwników. Ustawienia są przypisane do pełnego imienia i rodzaju postaci.
- Jednoznaczne profile z poprzednich wersji są przenoszone automatycznie. Przy zbieżności imion tego samego rodzaju postaci obowiązuje wybór po ID. Rozkazy nadal wymagają bieżącego ID i właściwych danych GMCP.

## 0.7.0-beta.54 — Dowódca

- Faza i czas mają stałe miejsce po lewej. W Wieży widać numer piętra. Alarmy HP i komunikaty odwrotu pojawiają się pod nazwą terenu, bez przesuwania zegara, Pauzy i Stopu.
- **Drużyna** służy do ustawiania postaci i ról. **Taktyka** zawiera osiem opcji globalnych. Kolor i zaznaczenie tarczy wskazują stan ochrony. Pozostałe ustawienia są pod **⋯**.
- Obie wysokości belki zachowują dwa wiersze. Wąskie okna mają osobny rząd przycisków. Skrócone ostrzeżenie HP zachowuje procent zdrowia.
- Testy obejmują zmianę faz w jednym oknie, długie nazwy, klikanie ostrzeżeń, każdy przełącznik Taktyki oraz układ po zmianie rozmiaru okna i przeładowaniu profilu.

## 0.7.0-beta.53 — Górna belka wyprawy

- Domyślna **Wyprawa** zajmuje 44 px. W **Ustawieniach** przełącznik **Belka taktyczna** włącza widok **Taktyczna** z drugim rzędem na informacje o ochronie (64 px). Profil zapamiętuje wybór.
- Kliknięcie stanu lub zegara otwiera Sesję, nazwy terenu — Expowiska lub Wieżę, a napisu „Ochrona wł.” lub „Ochrona wył.” — Taktykę. W wąskim oknie menu **⋯** udostępnia ukryte skróty.
- Alarm zajmuje miejsce zegara, a przyciski pauzy i Stop pozostają na swoich miejscach. Po zatrzymaniu patrolu nadal widać wybrany teren.
- Przy zamkniętym menu zegar odświeża się bez kopiowania tras, dziennika i listy drużyny. Etykiety zachowują raz zarejestrowaną obsługę kliknięć.

## 0.7.0-beta.52 — Rozkazy i własne manewry niezależnie

- Własne zasłony i wycofanie w szyku mogą być wysyłane bez oczekiwania na potwierdzenie rozkazów. Rozkazy nie czekają na wynik własnego manewru. Każdy kanał ma osobne potwierdzenie GMCP i nadal respektuje gotowość, role i ustawienia.
- Przy równoległych próbach uwzględniamy potencjalne przejęcia napastników w limitach obciążenia. STOP, zmiana pokoju i gotowość właściwego wykonawcy porządkują odpowiednie oczekujące akcje.
- Regresje obejmują zbiorową osłonę z wycofaniem, własną zasłonę z rozkazem, niezależne potwierdzenia i wyłączone wycofanie.

## 0.7.0-beta.51 — Indywidualna gotowość pachołków

- Preferowane są zwykłe rozkazy indywidualne i zbiorowe dla premii bojowych osłony i ataku. Bez przywództwa pachołki zachowują natywne `parozkaz`. Potwierdzanie osłony bez wskazanego napastnika uwzględnia wszystkich napastników chronionej postaci.
- Ręczne rozkazy po jednoznacznej nazwie lub ID i komunikaty gotowości dotyczą wyłącznie właściwego wykonawcy. Inny wykonawca nie odblokowuje oczekującego manewru.
- Zachowano awaryjne 15 s bez informacji zwrotnej oraz potwierdzanie rzeczywistego przeniesienia w GMCP.

## 0.7.0-beta.50 — Wieża: uciekające istoty i ponowna eksploracja

- Komunikat o ucieczce istoty w panice wskazuje pokój do ponownego sprawdzenia. Kierunek musi odpowiadać rzeczywistemu wyjściu GMCP; atak wybieramy z aktualnych danych po dotarciu. Walka i alarm HP mają pierwszeństwo. Maksymalnie osiem priorytetowych pościgów na piętro.
- Martwa mozaika po zamknięciu eksploracji uruchamia maksymalnie dwa ponowne obchody z ponowną oceną wcześniej odwiedzonych pomieszczeń. W trakcie obchodu nie traktujemy poprzedniego komunikatu o spełnionym limicie jako dowodu ukończenia piętra. Dalszy brak aktywacji wymaga interwencji; nie wchodzimy na niepotwierdzoną mozaikę.
- Wyrzucenie z Kręgów kończy sesję, także gdy była wstrzymana. Bez automatycznego ponownego wejścia.
- Regresje: ucieczka do oczyszczonego pokoju z komunikatem lub bez niego, ograniczenie liczby obiegów i anulowanie po wygaśnięciu.

## 0.7.0-beta.49 — Widoczność etykiet HUD

- Przy ponownym użyciu etykiet menu odtwarzamy kolejność warstw: tło panelu i karty pozostają pod tekstem, ikonami i przełącznikami. Naprawia zasłoniętą nazwę „Ochrona innych graczy” po przejściu z Drużyny do Taktyki. Bez zmian w logice taktycznej.

## 0.7.0-beta.48 — Globalna taktyka

- Ochrona, wspólny cel, dołączanie do walki i doktryny to niezależne, zapamiętywane ustawienia taktyki. Działają bez profilu expowiska i w ręcznej walce, z dotychczasowymi zabezpieczeniami. Ochrona innych graczy i wspólna zasłona nie są wymagane do wspólnego celu.
- AutoExp i Wieża korzystają z tych samych globalnych przełączników, bez równoległego wydawania rozkazów przez Taktykę. /exp druzyna on/off zmienia globalny cel; /exp stop zatrzymuje chodzik, /exp taktyka off wyłącza wszystkie funkcje taktyki.
- Migracja: zachowujemy istniejący globalny wybór, w przeciwnym razie włączamy wspólny cel, jeśli był włączony w wybranym profilu, zapisanej Wieży lub obu starych opcjach rozkazów. Dołączanie pozostaje opt-in. Rozłączenie i STOP wszystkich wyłączają taktykę dla bezpieczeństwa.

## 0.7.0-beta.47 — Szybkie łupy i ciągły patrol

- Klasyczny AutoEXP po potwierdzonym policzeniu ciał wysyła wszystkie polecenia zbierania oraz odkładania zniszczonego sprzętu w jednej serii, bez osobnego timera na każdą komendę. Zachowuje kolejność i pojedyncze okno synchronizacji obciążenia (domyślnie 0,7 s). Nie kolejkuje ruchu w tej serii.
- Wznowienie walki, STOP, niezgodność pokoju i krytyczny HP blokują dalsze wysyłanie, jeśli są już znane w chwili wysyłania; komend przekazanych do serwera nie można cofnąć. Zabezpieczenia handlu, progi HP i dwusekundowe oczekiwanie przed liczeniem ciał pozostają bez zmian.
- Bez globalnego odpoczynku po pełnym obiegu: skrypt natychmiast zaczyna kolejny przejazd przez dostępne pokoje. Preferuje pokoje po okresie odnowy, lecz gdy żaden nie jest gotowy, wybiera wcześniejszy powrót zamiast bezczynności.
- Kwarantanna pomieszczenia z nadmiarem NPC, unikanym celem lub cudzą walką działa indywidualnie, nie blokuje bezpiecznej części trasy. Jednopokojowe profile i brak dostępnych innych pokojów nadal wymagają oczekiwania.
- Wieża (Kręgi Shoona) i opóźnienia sprzedaży/banku pozostają bez zmian. Regresje sprawdzają kolejność i natychmiastową wysyłkę łupów, anulowanie, okno obciążenia, ponowny obieg i kwarantannę.

## 0.7.0-beta.46 — Wsparcie po śmierci celu, walka przed łupami

- `wesprzyj` w klasycznym AutoExp dołącza do już trwającej lokalnej walki PvE także z NPC spoza listy celów profilu. Nadal obowiązuje lista omijanych istot, limit celów, odwrót i sprawdzanie aktualności GMCP.
- Nowa walka anuluje aktywne zbieranie łupów oraz jego timer; po walce liczymy ciała ponownie. Odpowiedzi na przerwane liczenie nie uruchamiają dalszego zbierania.
- Po zniknięciu poprzedniego celu nie czekamy na potwierdzenie jego ataku; ręczny wybór celu blokuje ponowne automatyczne celowanie przez 15 s, lecz wsparcie bez własnego ataku tylko przez 3 s. Dodano jawny komunikat wysłania wsparcia.
- Test regresji na danych GMCP z walki Uzzarny z goblinką w Bagnach, bez pola self_active, oraz test przerwania łupów.

## 0.7.0-beta.45 — Wesprzyj przed wyborem celu

- AutoExp i Wieża najpierw używają `wesprzyj`, gdy lokalna drużyna już walczy z dozwolonym NPC, a postać nie ma własnego ataku. Nie wymagają zgodności celów sojuszników ani uprzedniej porażki `zabij`.
- Potwierdzenie dowolnego własnego celu w GMCP kończy próbę wsparcia. Brak potwierdzenia pozwala ponowić próbę z ograniczeniem częstotliwości; zakończona walka anuluje próbę.
- Taktyka poza patrolem korzysta z `wesprzyj` przed rutynowymi rozkazami, zachowując warunki bezpieczeństwa i pierwszeństwo manewrów ratunkowych.

## 0.7.0-beta.44 — Zwarta Taktyka i diagnostyka HUD

- Usunięto zbędne przejścia między głównymi zakładkami Drużyna i Taktyka. Wszystkie siedem opcji Taktyki, w tym bieżąca doktryna i stan automatyki, mieszczą się na jednej stronie typowego ekranu laptopa.
- Krótsze wiersze przełączników i brak rezerwowania miejsca na paginację, gdy cały panel się mieści. Bardzo małe okna nadal mają paginację zamiast ucinania opcji.
- HUD nie zapisuje ponownie większego, zastanego marginesu podczas ukrywania lub przeładowania. Nie nadpisuje ustawień innych dodatków ani ikon natywnego paska Mudlet. Dodano `/exp hud diagnoza`.

## 0.7.0-beta.43 — Taktyka: doktryny i dołączanie do walki

- Zakładka Ochrona nazywa się Taktyka. Opcjonalne, zapamiętywane Doktryny przełączają Wojny/Przetrwania przy HP <60% / wszystkich HP >=85%. Stan doktryny potwierdza odpowiedź serwera; brak potwierdzenia nie wywołuje spamu. Wiedza jest rozpoznawana, ale nie wybierana automatycznie.
- Opcjonalne dołączanie poza patrolem do już walczącego sojusznika. Klasyczny EXP i Wieża zachowują własny wybór celu; po niepotwierdzonym ataku mogą użyć `wesprzyj` wyłącznie przy zgodnym, potwierdzonym wrogim NPC. Blokady bezpieczeństwa pozostają nadrzędne.

## 0.7.0-beta.42 — Wieża: bezpieczny odwrót przed pauzą

- Trzeci niezależny alarm HP w tym samym pokoju nie wstrzymuje automatu w miejscu zagrożenia; skrypt najpierw wraca do komnaty wejściowej i potwierdza brak walki. Po ręcznym wznowieniu nadal czeka na regenerację.
- Krytyczny HP gracza lub członka drużyny przerywa oczekiwanie na liczenie ciał, zbieranie oraz sprawdzanie mozaiki. Anuluje ich timery; opóźniona odpowiedź podczas odwrotu nie wznawia pracy.
- Utrzymujący się niski HP nie zatrzymuje własnego chodzika odwrotu. Wysłany pojedynczy krok nadal wymaga potwierdzenia; nie ponawiamy w ciemno ruchu.
- Regresje obejmują trzeci odwrót, krytyczny HP pachołka, przerwanie liczenia i zbierania, opóźnione odpowiedzi, regenerację i powrót do eksploracji.

## 0.7.0-beta.41 — Wieża: dodatkowe punkty za pokonane istoty

- Obsługa komunikatu o bladej iskrze: +1 punkt Kręgów, z odczytem aktualnego stanu „razem N”.
- Osobne sumy za istoty i zakończenie piętra; oba rodzaje nagród wliczane do historii i bieżącej sesji. Stan „razem” nie jest dodawany do przyrostu.
- Powtórzone i starsze komunikaty w tej samej instancji nie podwajają punktów; nowe sesje nie doliczają historycznych nagród. Iskra nie oznacza oczyszczenia piętra.
- Zgodność z dotychczasowymi zapisami i regresje księgowania punktów.

## 0.7.0-beta.40 — Wspólne przyciski i komendy Wieży

- Górny pasek, API i aliasy `/exp start|pauza|wznow|stop` używają wspólnego dyspozytora. W Kręgach Shoona start wybiera Wieżę także po STOP lub przeładowaniu, zamiast uruchamiać ostatnie klasyczne expowisko. Zatrzymuje również pozostawiony klasyczny patrol przed weryfikacją wejścia.
- STOP anuluje oczekującą odpowiedź na mozaikę, zatrzymuje sesję Wieży i nie wyłącza niezależnej Ochrony. Wymaganie mozaiki powrotnej pozostaje bez zmian.
- HUD rozpoznaje Wieżę nawet przed startem i udostępnia właściwe akcje oraz komendy ustawień zamiast klasycznych profili.
- Testy regresji: przyciski start/pauza/wznow/stop, aliasy CLI, restart, opóźniona odpowiedź po STOP, stary patrol w Wieży i klasyczne EXP poza Wieżą.

## 0.7.0-beta.39 — Wieża: AUTO, strażnik, kolory pokojów i sesja

- Opcjonalny automatyczny awans: `/exp wieza auto on|off` (domyślnie wyłączony). Aktywna mozaika, brak walki i próg HP, jedno przejście; następnie nowy poziom/area_id, mapper, świeże GMCP oraz ponowne potwierdzenie mozaiki powrotnej. Nie ponawiamy niepotwierdzonej komendy.
- `ob mozaike` przed rozpoczęciem walki na nowej lokacji (walka już trwająca i bezpieczeństwo mają pierwszeństwo). Licznik serwera i komunikat „Dosc istot padlo” kierują do strażnika zamiast wymagać wyczyszczenia całego piętra. Neutralny strażnik może poczekać do spełnienia warunku; jeśli brak innych dróg, automat może wrócić do niego wcześniej. Nie zgadujemy procentów. Po spełnieniu limitu szukamy nieodkrytego strażnika bez zbędnych walk z neutralnymi NPC; przed awansem czekamy na regenerację HP.
- Lokalny i globalny komunikat aktywacji mozaiki. Przed awansem nadal potwierdzenie przez `ob mozaike`.
- Trwałe kolory pokoi w mapperze (błękit/pomarańcz/mięta), niezależne od chwilowego podświetlania chodzika.
- Wyniki każdego piętra, suma nowych punktów w bieżącej sesji, `/exp wieza sesja` oraz raport po STOP. Historyczna punktacja nadal zapisywana osobno.
- Regresje symulacyjne: odłożenie strażnika, pominięcie zbędnej odnogi, automatyczny awans i jego timeout, suma dwóch poziomów, trwały kolor mapy.

## 0.7.0-beta.38 — Punkty Kręgów, sygnał mozaiki i przełącznik wspólnego celu

- Z komunikatu serwera `Poziom N jest czysty. Zyskujesz X punktow Kregow (razem Y).` odczytujemy poziom, nowe punkty i łączną liczbę punktów. Dane przechowywane są trwale, z identyfikatorem `area_id`, a ponowne pojawienie się tego samego komunikatu nie nalicza punktów drugi raz.
- Po dotarciu do aktywnej mozaiki i zakończeniu sesji wyświetlane jest podsumowanie poziomu; nowe komendy `/exp wieza punkty` i `/exp wieza historia` pozwalają odczytać ostatnie wyniki.
- `Gdzies w komnacie straznika rozjarza sie mozaika przejscia.` ustawia stan `Przejscie odblokowane` w `/exp wieza status`. Skrypt nie zgaduje pokoju ani warunków 80% + boss i nie przechodzi automatycznie dalej.
- Naprawiono przełącznik **Wspólny cel ataku** w HUD podczas sesji Wieży: podgląd Wieży wcześniej pomijał pole `partyAttack`, a kliknięcie włączało rozkazy tylko w wybranym profilu klasycznego EXP, bez zmiany koloru i bez wpływu na zachowanie Wieży. Teraz opcja Wieży ma własny trwały stan (domyślnie włączony), GUI i `/exp druzyna on|off` zmieniają tę samą opcję i rzeczywiście kontrolują rozkazy drużyny; klasyczne expowisko zachowuje swoje ustawienie.
- Bez zmian pozostaje ustalona strategia: eksploracja jednego piętra i ręczne `stan na mozaice`.
- Dodano regresję z wynikiem +4 / razem 14, potwierdzeniem mozaiki, deduplikacją, odrzucaniem wyniku innego poziomu, trwałością zapisu i raportem końcowym.

## 0.7.0-beta.37 — Wieża: chodzik wraca ze ślepych zaułków i atakuje neutralne NPC

- Naprawiono wyścig zdarzeń oficjalnej Chimery: `chimera.walk.arrived` może zostać wyemitowane z callbacku mappera **przed** `chimera.room.changed` obsługiwanym przez Wieżę. Dotąd zakończenie automatycznego odwrotu z odnogi/ślepego zaułka powodowało fałszywą pauzę „Ruch poza kontrolą Wieży”.
- Ostatni pokój trasy chodzika otrzymuje jednorazowe potwierdzenie własności przejścia. Zewnętrzny ruch gracza nadal wstrzymuje automat; nie poluzowano identyfikacji piętra ani potwierdzania GMCP.
- NPC w Kręgach Shoona mogą mieć `relation="neutral"` **przed pierwszym atakiem**. Wieża dobiera teraz `kind="npc"` o relacji `neutral` lub `hostile`, nadal wykluczając sojuszników, drużynę i graczy.
- Testy regresji odtwarzają zagnieżdżoną kolejność zdarzeń mapper → walker → Tower, cofanie ze ślepego zaułka, walkę z neutralnym NPC i ochronę sojuszników.
- **Nadal jedno piętro:** wejście po potwierdzonej mozaice powrotnej, wyjście tylko ręczne `stan na mozaice`.

## 0.7.0-beta.36 — Wieża: łupy tylko po spotkaniu z wrogami, niebieska komnata startowa

- Puste pomieszczenia są oznaczane jako oczyszczone bez zbędnych poleceń `policz ciala`, `wez ...`, `wloz monety do plecaka` i `napelnij plecak`. Zbieranie włącza się tylko po wykryciu wrogiego NPC, potwierdzonej walce lub zabiciu przez członka drużyny w tym pokoju.
- Komnata startowa z potwierdzoną mozaiką powrotną jest wyraźnie oznaczona błękitem (RGB 96/165/250) i niebieskim obramowaniem na mapperze. Podświetlenie jest przywracane po zdarzeniach oficjalnego mappera; wcześniejsze własne obramowanie jest zachowywane i odtwarzane przy zatrzymaniu.
- Testy regresji sprawdzają brak zbierania w pustych korytarzach i oznaczenie startu, również po odświeżeniu mapy.
- Przedmioty na ziemi w pokoju bez wrogów i bez walki nie są automatycznie wykrywane w tej wersji.

## 0.7.0-beta.35 — Wieża: start z mozaiki powrotnej i pojedyncza obsługa aliasu

- **Poprawiono błąd**: `/exp wieza start` odrzucał prawidłową komnatę wejściową, gdy opis/nazwa pokoju różniły się od sztywnego wzorca `Platforma mozaiki nad pustka`.
- Start wymaga teraz potwierdzenia od serwera: skrypt automatycznie wysyła `ob mozaike`, rozpoznaje odpowiedź `Mozaika tli sie zimnym blaskiem.` i dopiero wtedy zapisuje safe lock oraz rozpoczyna eksplorację. Błędna, opóźniona lub nieobecna odpowiedź nie uruchamia bota.
- Naprawiono **podwójne komunikaty i wykonywanie akcji**: opcjonalny alias `/exp wieza [start|...]` nakładał się na osobne aliasy. `/exp wieza` pokazuje teraz tylko status, a każde `/exp wieza start|...` pasuje do pojedynczego aliasu.
- Testy: alternatywna nazwa pomieszczenia, brak mozaiki powrotnej, brak odpowiedzi i ponowienie komendy podczas weryfikacji.

## 0.7.0-beta.34 — Wieża: eksperymentalne czyszczenie jednego piętra

- Dodano `/exp wieza start|pauza|wznow|stop|status` dla losowych pięter Kręgów Shoona. Bot odkrywa wyjścia z GMCP, korzysta z oficjalnego mappera/walkera, dobiera wrogich NPC i nie ma żadnego automatycznego przejścia przez mozaikę.
- Na każdym piętrze zapamiętuje lokalne schronienie (komnata wejściowa), nieodwiedzone wyjścia i oczyszczone pokoje. Pozwala wracać do sprawdzonych lokacji i wstrzymuje się przy braku pewnych danych lub pętli zagrożenia.
- Odróżnia mozaikę powrotną, nieaktywną i aktywną. Po powrocie do aktywnej mozaiki pozostaje na niej, a przejście `stan na mozaice` należy do gracza.
- Nowy zbieracz dla Wieży (`/exp wieza lup dodaj|usun|lista`): przedmioty z ziemi i policzonych ciał, `wloz monety do plecaka`, `napelnij plecak`; bez sprzedaży. Zabezpieczenie przed równoległym oficjalnym zbieraczem.
- Integracja z paskiem HUD, statusami i ochroną drużyny, ale odrębny planer trasy i sesja EXP. Dodano regresje symulacyjne `tests/tower_mock.lua` oraz instrukcję `docs/TOWER.md`.
- **Beta wymaga testów na żywo w Mudlecie; używaj pod nadzorem.**

## 0.7.0-beta.33 — Obrona 3.0: jeden planner, cztery role, prostsze menu

- Zastapiono role TANK/OFF TANK/STANDARD/ASEKURACJA/SUPPORT czterema zrozumialymi rolami: **Obronca**, **Asekurant**, **Zrownowazony** (domyslna) i **Chroniony**. Chroniony normalnie uczestniczy w walce, ale nie przejmuje przeciwnikow i otrzymuje dodatkowy priorytet ochrony.
- **Jeden planner** ocenia stan HP i tempo obrazen, zagrozenie, role, indywidualne limity napastnikow i gotowosc do manewru kazdej postaci. Usunieto niezalezne zadania `Chroń mnie`, `Chroń osobe`, `Wsparcie`, `Rezerwa`, stare wskazania celu i wszystkie ich ukryte blokady.
- Migracja zapisanej konfiguracji (schema 3) przepisuje stare role do nowych; historyczna **Rezerwa** jest wylaczana zamiast automatycznie wysylana do walki. Stare wskazania chronionych osob sa kasowane, a zaawansowane reczne progi sa zachowywane.
- Role i indywidualne opcje NPC sa zapamietywane; po zmianie ID w GMCP profil odtwarzany jest tylko przy **jednoznacznie rozpoznanym imieniu i typie NPC**, bez zgadywania przy identycznych imionach.
- Menu postaci zawiera w jednym panelu przelacznik uczestnictwa, cztery role wybierane radiowo i ustawienia zaawansowane HP/obciazenia. Ogolne ustawienia rozkazow zbiorowych, wycofania i masowych zaslon nadal sa dostepne.
- Na pasku **Ochrona ●** oznacza aktywny system kolorem zielonym, a nieaktywny zoltym. Klikniecie poza rozwijanym menu zamyka je, nie przechwytujac klikniec w oknie walki, Kondycjach i mapperze.
- Zasady odnowienia szyku (15 s dla wykonawcy) i priorytet ratowania zagrozonej postaci pozostaja zachowane. Komendy ataku nie zuzywaja odnowienia zaslony.
- Testy: `tests/defense_unified_roles.lua` (migracja, ratunek dowodcy, ochrona priorytetowa, pamiec profili), `tests/hud_rework.lua` (role inline, dioda i klikniecie poza menu).

## 0.7.0-beta.32 — diagnostyka brakujacych zaslon i awaryjna ochrona dowodcy

- Gdy `/exp taktyka status` pokazuje zagrozenie, ale nie ma planu, raport podaje **ile napastnikow widzi sam planner w Combat.State**, liczbe relacji GMCP oraz dla kazdego pacholka efektywna role, zadanie i konkretny powod odrzucenia. Nie przedstawia juz niesprawdzonego stwierdzenia `gotowa; brak planu` jako wyjasnienia.
- Przy niebezpiecznie niskim HP dowodcy (alarm albo ostrzezenie z HP <=55%) bezpieczny pacholek moze przerwac przydzial `Chroń wybraną osobę`, by uratowac dowodce. Wyrazne zadania `Rezerwa` i `Wspieraj mój cel` oraz rola Wsparcie pozostaja wykluczone; zachowane sa GMCP identyfikacja NPC, rzeczywiste odnowienie manewru, prog HP, limit obciazenia i ochrona przed zaslanianiem nieistniejacego celu.
- Regresja `tests/defense_empty_plan.lua` odtwarza 3 moby atakujace dowodce z 54% HP i zdrowych wojownikow, a takze sytuacje, gdy brak relacji ataku w GMCP albo istota nie jest rozpoznana jako NPC-sojusznik.
- Uwaga: przyczyna z konkretnego zdjecia z gry nie jest jeszcze potwierdzona odczytem GMCP z tamtej chwili. Wersja dostarcza potrzebne dane, by ja rozstrzygnac zamiast zgadywac.

## 0.7.0-beta.31 — ratowanie pachołka mimo przydzielonej roli osłony

- Poprawiono logikę `asekuracja`: przydział pierwszego pachołka do ochrony lidera nie blokuje już ratunkowej zasłony tego pachołka, gdy jego HP spada do 50% i algorytm wykrywa zagrożenie. Poprzednio próg `minion_cover_hp=50` traktował pachołka na 50% HP jak zdrowego obrońcę i zakazywał liderowi osłony.
- Reguła zachowania przydziału ochrony nadal działa dla stabilnego, zdrowego pachołka. Ratunek nadal respektuje rzeczywiste limity HP/obciążenia wykonawcy.
- Gdy planner nie znajdzie możliwości bezpiecznej zasłony, tekst decyzji Obrony wyjaśnia powód osobno dla dowódcy i pachołków: HP poniżej progu, limit napastników, cooldown, wyłączenie lub brak przydziału. Dostępny ratownik bez planu zostaje jawnie zasygnalizowany.
- Nowy test `tests/defense_ally_rescue.lua`: jeden silny mob, pierwszy pachołek HP 50%, dowódca asekuracja, stabilny vs alarmowy stan i zachowanie progu bezpieczeństwa 75%.

## 0.7.0-beta.30 — zaslony przy wielu napastnikach

- Obrona nie czeka na ponowny pakiet `Group.State` po przejsciu do nowego pokoju: niezmieniony sklad druzyny moze nie generowac nowego zdarzenia. Zanim podejmie decyzje, nadal wymaga danych `Room.Entities` i `Combat.State` z aktualnej lokacji oraz poprawnego, kompletnego snapshotu GMCP.
- Komenda `rozkaz ID zaslonic ciebie` nie wskazuje pojedynczego napastnika. Potwierdzenie sukcesu uznaje teraz przeniesienie **dowolnego z napastnikow** zaatakowanej postaci w chwili wydania rozkazu, a nie wylacznie pierwszego z listy. To ogranicza bezczynne oczekiwanie i pozwala szybciej angazowac drugiego wolnego pacholka.
- Pieciu lub wiecej napastnikow przy HP <=85% wywoluje ostrzezenie, a przy HP <=65% alarm ratunkowy nawet bez wystarczajacej historii obrazen. Osmiu slabych przeciwnikow przy pelnym HP nie powoduje alarmu.
- Wariant zbiorowy wciaz podlega limitom przejecia napastnikow; gdy nie jest bezpieczny, automat wybiera indywidualne zaslony zamiast bezczynnosci.
- Nowe testy `tests/defense_heavy_aggro.lua` odtwarzaja sytuacje: 8 przeciwnikow przy postaci, spadek 73% do 50%, 2 zdrowych wojownikow, brak powtornych danych grupy po ruchu i serwerowy wybor innego napastnika niz pierwszy na liscie.

## 0.7.0-beta.29 — Obrona 2.0: dynamika HP, gotowosc jednostek i pasek decyzji

- Obrona śledzi rzeczywisty spadek HP z GMCP (osobno ostatnie 5 i 25 sekund), rozróżnia stabilny stan, ostrzeżenie i stan ratunkowy. Silny pojedynczy cios lub szybkie zbliżanie się do 35% HP powoduje wcześniejszą próbę ratunku także przy jednym napastniku.
- Priorytet ratowania życia wyprzedza optymalizację szyku, ale nie omija granic HP, limitu przejmowanych przeciwników ani ochrony ratownika, który sam gwałtownie traci zdrowie.
- Poprawiono zachowanie roli Ochrona innych i automatycznych zadań pachołków. Przy zasłanianiu dowódcy komenda to `rozkaz <ID> zaslonic ciebie`; bezpieczna osłona całej drużyny zachowuje `rozkaz druzynie zaslonic ciebie`.
- Cooldown manewru (15 s) zapisujemy na ID **wykonawcy**, nie na rozkazującym ani na slocie P1/P2. Komunikat `<imię> jest gotow[ay] do kolejnej zmiany w szyku.` natychmiast odblokowuje tę postać. Ataki i samo wydawanie rozkazów nie nakładają 15-sekundowej blokady.
- Krótki bufor potwierdzenia GMCP pozostaje zabezpieczeniem przed powtarzaniem komend; nie blokuje na 15 s całej drużyny. Nie wymagamy cyklicznego ponawiania niezmienionego Group.State/Room.Entities w każdej 15-sekundowej przerwie.
- Pasek na górze wyświetla teraz bieżące rozumowanie Obrony obok fazy walki, zaś nazwa expowiska i czas są bliżej przycisków sterowania. Zachowano jedną wysokość 44 px i małe szerokości okna.
- Regresje `tests/defense_risk.lua` badają uratowanie postaci po gwałtownym spadku HP, niezależne cooldowny pachołków, poprawne składnie rozkazów i wariant zbiorowy.

## 0.7.0-beta.28 — szybkie przejscie po walce bez zbierania lupow

- Po **potwierdzonym przez GMCP** zakonczeniu walki AutoExp bez zarobku natychmiast kontynuuje wybor kolejnego celu lub pokoju. Nie czeka juz 7 sekund na nieaktywne zbieranie lupow.
- To samo dotyczy profilu z wlaczonym zarobkiem, ale pusta lista lupow.
- Gdy zarobek jest wlaczony i faktycznie skonfigurowano lupy, pozostaje dotychczasowa zwloka `economyLootGrace` (domyslnie 2 s) na synchronizacje cial i bezpieczne uruchomienie zbierania.
- Bez zmian pozostaja warunki bezpieczenstwa: walka musi byc zakonczona w GMCP, stan istot musi byc aktualny, ruch podlega ograniczeniom mappera i ewentualnemu odpoczynkowi.
- Regresje `tests/no_loot_combat_resume.lua` obejmuja wszystkie trzy warianty.

## 0.7.0-beta.27 — awaryjny odwrot natywnym chodzikiem, pokoj po pokoju

- `/exp stop` i przycisk STOP zatrzymuja tylko wyprawe, nie aktywna automatyke Obrona. Wylaczenie Obrony pozostaje jawne: `/exp taktyka off`.
- Kolejnosc celow `/exp cel` pozostaje nadrzedna; NPC z tego samego poziomu priorytetu sortowane sa wg rzeczywistego procentowego HP z GMCP. Remisy zachowuja obecny cel.
- Niepowodzenie zmiany celu podczas walki (oslanianie, brak potwierdzenia GMCP) **nie uruchamia odwrotu**. AutoExp pozwala walki trwac, zachowuje rzeczywisty cel na 15 s i stara sie ustawic na niego pozostala druzyne (tylko dowodca z `/exp druzyna on`). Rozkazy sa ograniczane czasowo i nie sa wysylane do niepotwierdzonych celow.
- Niepotwierdzony atak otwierajacy, gdy walka nie zaczela sie w ogole, oznacza pauze zamiast odwrotu.
- Test `tests/priority_focus_interception.lua`, regresje stopu i nieudanego ataku.


- Natywny `walker.go` prowadzi od teraz do **kolejnego pokoju trasy** wyznaczonej przez mapper, nie od razu w jednej sesji do schronienia.
- Po `chimera.walk.stopped(reason="atak")` AutoExp zachowuje docelowy numer schronienia i po potwierdzeniu pozycji GMCP/mapper uruchamia `walker.go` ponownie dla kolejnego kroku, także podczas walki.
- Opoznione potwierdzenie ruchu nie powoduje wyslania dwoch krokow ani falszywej pauzy z powodu recznej komendy.
- Zabezpieczenia: maksymalnie 4 przerwania na tej samej lokacji, najwyzej 3 odwiedziny danego pokoju podczas jednego odwrotu, inne powody przerwania bez automatycznego wznowienia.
- Oryginalne ustawienia chodzika (0,6 s i reakcja na atak) odtwarzamy dopiero po dojsciu do schronienia, przerwaniu albo zatrzymaniu AutoExp.
- Dodano regresje `tests/native_retreat_reissue.lua`.

## 0.7.0-beta.26 — schronienie na mapperze i odwrot chodzikiem

- `/exp bezpieczna` zapisuje teraz oba identyfikatory: GMCP oraz zweryfikowany numer pokoju Mudleta (`safeMap`). Stare profile z samym hashem GMCP nadal dzialaja, jesli mapper umie rozpoznac lokacje.
- Przy awaryjnym odwrocie AutoExp preferuje natywny `walker.go(numer)` (ta sama implementacja co `/idz numer`), tymczasowo ustawia opoznienie na 0,6 s i tryb ataku `ignoruj`, a po dojsciu, przerwaniu lub zatrzymaniu odtwarza poprzednie opcje. Zapis zabezpieczajacy pozwala odtworzyc je takze po restarcie Mudleta.
- Przy braku trasy natywnej pozostaje awaryjne przejscie GMCP, ale po wykryciu powracania do tych samych pokoi automat alarmuje i wstrzymuje odwrot zamiast bez konca odbijac sie miedzy pomieszczeniami.
- Puste `Room.Info.exits` wyzwala detekcje naglej ciemnosci tylko, gdy wyjscia zniknely w **tej samej lokacji aktywnego expowiska**. Puste wyjscia na trasie do sklepu lub banku nie zrywaja automatu. Komunikat `Ciemne miejsce.` pozostaje niezaleznym alarmem.
- Nowy test regresji `tests/native_shelter_mapper.lua`.

# Zmiany

## 0.7.0-beta.25

- Patrol pamięta docelowy punkt przy przechodzeniu przez pokoje pośrednie i po odpoczynku. Niespójna droga prowadząca ponownie do przebytego pokoju w tym samym odcinku wywołuje komunikat z identyfikatorami zamiast kolejnego ruchu.

## 0.7.0-beta.24

- Limit celów EXP pomija walkę w zatłoczonym pokoju. Patrol może przechodzić przez ten pokój w obie strony, także w trwającej walce. Jedyne wyjście pozostaje dostępne nawet bez znanej dalszej trasy.

## 0.7.0-beta.22

- Powrót po utracie światła kończy wyprawę w schronieniu. Przy braku drogi lub potwierdzenia ruchu XP podaje powód interwencji.
- Patrol i handel zlecają chodzikowi sąsiednie pokoje. Zagrożenie lokalne wyklucza pokój do końca obiegu.
- Ochrona podczas ręcznego ruchu i odwrotu, czasowe pierwszeństwo ręcznych rozkazów, rozróżnienie odpoczynku i alarmu w HUD.
- Regresje obejmują zapis śmiertelnego przejścia w ciemności, potwierdzone przejścia nazwane i spóźnione zdarzenia ruchu.

## 0.7.0-beta.16 — odświeżanie podczas odpoczynku

- Saferoom prosi o brakujące Room.Entities przez oficjalne refresh_entities co 5 s zamiast czekać bez końca przy pełnej regeneracji. Wznowienie nadal wymaga poprawnych danych.
- Odpoczynek w saferoom i po odmowie ruchu nie wysyła komendy `stan`. Kondycja i siły są oceniane z aktualizacji GMCP; osobne odświeżanie brakujących Room.Entities pozostaje aktywne.
- Status podaje konkretną blokadę odpoczynku (walka, dane, HP postaci/drużyny, siły) albo czas do wznowienia.
- Regresja odtwarza pełną regenerację bez pakietu lokacji i automatyczny powrót po jego odświeżeniu.

## 0.7.0-beta.15 — odwrót przez nazwane wyjścia

- Awaryjny odwrót obsługuje wyjścia GMCP takie jak `wyjscie`, także bez znanego identyfikatora celu (`false`). Nadal wysyła pojedynczy krok i czeka na potwierdzenie zmiany pokoju. Nie zgaduje wyjść, których nie ma w GMCP.
- Komunikat odwrotu nie przypisuje każdej przyczyny do niskiego HP.
- Regresje: jedyne nazwane wyjście ze znanym i nieznanym celem, brak duplikatów oraz dotarcie do schronienia.

## 0.7.0-beta.14 — sprzedaż kamieni

- Kategoria `kamienie` wysyła cztery komendy sprzedaży z normalnym odstępem, pozostałe kategorie jedną. Bank następuje po czwartej komendzie i jej odstępie. STOP i opuszczenie sklepu anulują pozostałe próby.

## 0.7.0-beta.13 — priorytety podczas trwającej walki

- Ponowny wybór celu według listy również podczas walki: przybycie wyższego priorytetu i śmierć przeciwnika nie wymagają zakończenia całej walki. Aktualny przeciwnik jest zachowany w obrębie tego samego priorytetu.
- Jedna oczekująca komenda ataku; brak potwierdzenia zmiany celu uruchamia powrót do saferoom.
- Przekroczenie limitu celów XP podczas walki uruchamia bezpośrednio powrót do saferoom. NPC spoza listy nadal nie zwiększają licznika.
- Testy obejmują yuan-ti przed ettinami, automatycznie wybraną goblinkę, stabilne cele, przybycia i wzrost do pięciu ettinów przy limicie trzech.

## 0.7.0-beta.12 — saferoom i ponowienie patrolu

- Pierwsza niebezpieczna lokacja jest omijana. Kolejna przeszkoda lub brak obejścia uruchamia powrót do saferoom zamiast pauzy. Odwrót używa pojedynczych kroków GMCP; brak drogi lub potwierdzenia uruchamia alarm i ponowną próbę po 30 s.
- Saferoom jest zaufanym schronieniem: słaby agresor nie powoduje dalszej ucieczki, a taktyka może działać podczas walki. Po walce wymagane są HP powrotu całej obserwowanej drużyny, co najmniej 30% sił oraz dane Entities. Komenda stan odświeża kondycję co 5 s.
- Po regeneracji przerwa wynosi 30 s, rośnie o 30 s przy kolejnych powrotach, maksymalnie do 150 s na wyprawę. Pamięć zagrożeń pozostaje aktywna. STOP i ręczna pauza anulują procedurę.
- Niepotwierdzony atak na żywy cel o wyższym priorytecie prowadzi do saferoom zamiast pomijania go na rzecz kolejnego typu NPC. Limit nadal liczy wyłącznie cele XP; omijanie cudzych walk zachowane.
- Testy symulowane Lua 5.1/5.4; wymagana próba w żywym Mudlecie.

## 0.7.0-beta.11 — ochrona przed krążeniem między lokacjami

- Niebezpieczny pokój jest zapamiętywany przez 120 s. Patrol sprawdza także pokoje pośrednie całej trasy chodzika; dwa spokojne pokoje ani rozpoczęcie innej walki nie kasują tej pamięci. Świeże, poprawne dane GMCP z danego pokoju mogą usunąć jego blokadę wcześniej.
- Przy ucieczce preferowane są przejścia do nieodwiedzonych ostatnio pokoi. Gdy wszystkie trasy patrolu prowadzą przez zapamiętane zagrożenie, automat próbuje nowego wyjścia z GMCP, również poza zapisaną trasą. Nie jest to potwierdzenie bezpieczeństwa nieznanego pokoju — po wejściu ponownie ocenia NPC.
- Obejście i ucieczka mają wspólny limit 8 prób ruchu. Brak nowego przejścia powoduje pauzę i alarm zamiast powrotów między sąsiednimi pokojami. Ze spokojnej ślepej uliczki automat nie wraca sam w znane zagrożenie; potrzebne jest przejęcie sterowania lub wznowienie po zmianie warunków.
- Pamięć dotyczy bieżącego uruchomienia i identyfikatorów lokacji, nie zmiennych ID NPC. Krytyczny odwrót, odpoczynek po zmęczeniu i własność kroków zachowują dotychczasowe zabezpieczenia.

## 0.7.0-beta.10 — kolejność celów i odpoczynek po odmowie ruchu

- Cele wybierane są według kolejności wpisów NPC, nie kolejności Entities. Wszystkie dostępne gobliny poprzedzają goblinki, a te smoki. Przy nakładających się fragmentach nazw wygrywa najdłuższy pasujący wpis (goblinka nie trafia do kategorii goblin). Trwająca walka nie jest przerywana, a unikanie NPC i limity nadal obowiązują.
- Komunikat `Jestes tak zmeczona/zmeczony, ze nie mozesz isc w tym kierunku.` podczas własnego ruchu wstrzymuje patrol, ucieczkę, awaryjny odwrót i przejście handlowe. Siły są liczone jako `100 − Char.Vitals.fatigue`.
- Wznowienie wymaga nowego odczytu Vitals po odmowie oraz minimum 30% sił poza walką albo 10% w walce. Jest też minimalne 2 s oczekiwania; brak danych nie pozwala ruszyć. Próg jest oceniany ponownie przy zmianie walki.
- Odmowa ze zmęczenia nie zużywa limitu niepotwierdzonych prób. Zachowujemy kierunek awaryjnego/handlowego kroku i cel zwykłego chodzika. STOP i pauza anulują oczekiwanie, a późniejsze GMCP nie uruchamia automatu.

## 0.7.0-beta.9 — podnoszenie łupów z ziemi

- Po policzeniu ciał automat najpierw wysyła po jednym `wez KATEGORIA` dla listy łupów profilu, np. `wez bronie`, `wez zbroje`, `wez kamienie`. Następnie zbiera te kategorie z kolejnych ponumerowanych ciał.
- Podnoszenie z ziemi działa także przy potwierdzonym braku ciał. Liczenie poprzedza podnoszenie, aby odpowiedź o braku przedmiotu na ziemi nie została uznana za wynik liczenia.
- Kolejka zachowuje tempo, STOP, kontrolę lokacji i obsługę błędów wysyłania. Lista jest kopiowana na początku zbierania; odłożenie uszkodzonego sprzętu następuje po wszystkich próbach zbierania.

## 0.7.0-beta.8 — sprzedaż według listy łupów

- Sklep sprzedaje wyłącznie kategorie wpisane na liście łupów aktywnego profilu, w tej samej kolejności: np. `sprzedaj bronie`, `sprzedaj zbroje`, `sprzedaj kamienie`. Jedna kategoria oznacza jedną komendę, bez dodatkowej sprzedaży zbroi.
- Lista na dany kurs jest kopiowana przy jego rozpoczęciu; powtórzone wpisy są usuwane niezależnie od wielkości liter. Pusta lub nieprawidłowa lista zatrzymuje kurs przed podróżą.
- Każda sprzedaż zachowuje ustawione tempo. Bank następuje po ostatniej komendzie i jej odstępie; STOP oraz opuszczenie sklepu przerywają kolejkę. Wysłanie komendy nie stanowi potwierdzenia sprzedaży przez sklep.
- Menu i komunikaty opisują wybrane kategorie zamiast stałej pary bronie/zbroje. Zbieranie korzysta z dotychczasowej listy łupów.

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

## 0.7.0-beta.5 — przeciwnik odszedł bez pozostawienia ciała

- Odpowiedź „Nie widzisz tu niczego takiego.” na własne `policz ciala` oznacza zero ciał; po standardowym sprzątaniu automat kontynuuje patrol zamiast pauzować po 5 s.
- Obsługa działa wyłącznie podczas oczekiwania na liczbę ciał w bieżącej lokacji, przy aktywnej i niewstrzymanej wyprawie. Nie zmienia już potwierdzonej liczby ciał ani nie wznawia automatu po STOP.
- Brak odpowiedzi nadal powoduje pauzę; testy obejmują odejście przeciwnika, wznowienie patrolu, odpowiedzi niepowiązane, duplikaty, zmianę lokacji i STOP.

## 0.7.0-beta.4 — koncentracja celu i ręczne rozkazy

- Pachołki w zadaniu Automatycznie wyrównują cel do postaci, gdy już walczą z innym wrogim NPC. Osłony zachowują wyższy priorytet.
- Ręczny parozkaz nie wyłącza automatyki pachołków. Rozpoznany adresat dostaje 15 s przerwy na odpowiedni rodzaj działania: atak/wsparcie albo osłonę. Przy niejednoznacznym adresacie przerwa obejmuje oba pachołki.
- Polecenia stanu i ekwipunku nie blokują taktyki; zmiana celu nie odbiera możliwości osłony, a ręczna osłona nie blokuje koncentracji celu.
- Wspólny atak drużyny (po włączeniu rozkazów zbiorowych) wyprzedza osobne wsparcia pachołków. Gotowość, aktualny cel PvE i ręczne blokady pozostają wymagane.
- Zmiana ID pachołka unieważnia starą próbę i nakłada przerwę także na koncentrację celu.
- Nowe regresje obejmują potwierdzenia celu, brak powtórnych rozkazów, priorytet ochrony, zakres ręcznych poleceń, wznowienie po 15 s, zmianę tożsamości i STOP.

## 0.7.0-beta.3 — jeden rząd i krótkie menu expowisk

- Nazwa terenu, czas i zarobek mieszczą się w pasku obok przycisków sterowania; bez dodatkowego rzędu i marginesu konsoli.
- Powtórne kliknięcie zakładki zamyka menu, także po wejściu w jego podmenu.
- Przy Taktyce i Expowiskach kółka oznaczają wyłączenie (szare), pauzę (żółte) i włączenie (zielone).
- Menu expowisk pokazuje trzy najbliższe osiągalne tereny według kosztu dojścia na mapie; pełna lista otwiera osobne okno z podziałem na strony.
- Każdy teren zajmuje jeden wiersz z osobnym przełącznikiem zarobku. Przeliczanie odległości następuje przy otwarciu menu i zmianie lokacji, zamiast przy każdym odświeżeniu zegara.
- Przycisk play uruchamia wybrany teren, pauza zatrzymuje czas, a kolejne play wznawia tę samą wyprawę.

## 0.7.0-beta.2 — położenie i wygląd HUD-u

- Pasek przy górnej krawędzi obszaru Mudleta (`y=0`), niezależnie od wcześniejszego marginesu konsoli.
- Zwarte, płaskie menu po lewej, wolna przestrzeń pośrodku i małe przyciski po prawej; menu otwierane pod przyciskiem.
- Etykieta AutoEXP rezerwuje miejsce nad tekstem gry; długa nazwa terenu nie usuwa zegara.
- Zmiany marginesu nie wywołują ponownego renderowania w pętli; ukrycie i przeładowanie przywracają poprzedni margines.

## 0.7.0-beta.1 — rework

- Zwięzły górny HUD w stylu ChimeraVIP: Drużyna i role, Taktyka, Expowiska, pauza, STOP i ustawienia.
- Mała etykieta aktywnego terenu z czasem wyprawy, pauzą i oznaczeniem auto-zarobku.
- Zintegrowana taktyka pochodząca z Tacticus NG beta.15; bez powielania HP drużyny.
- Jedna próba manewru naraz, filtrowanie głównego tanka, ochrona przed starym callbackiem i zachowanie ręcznego sterowania.
- Patrol i taktyka współpracują w fazie walki; taktyka czeka podczas ruchu, handlu i pauzy.
- Profile zachowane w przestrzeni `autoexp`; auto-zarobek edytowany osobno dla każdego terenu.
- Read-only wykrywanie znanych konfliktów z oficjalną Chimerą, starym Tacticusem i hookami automatyzacji.
- Modułowe źródła i powtarzalny build jednoplikowej paczki kompatybilnej z instalatorem.
- Regresje Lua 5.1/5.4 dla nowego HUD-u, koordynacji, tożsamości, STOP i instancji; zachowane testy patrolu, handlu i aktualizatora.

Wydanie przed próbą w żywym Mudlecie. Szczegóły i ograniczenia: `docs/REWORK.md`.
