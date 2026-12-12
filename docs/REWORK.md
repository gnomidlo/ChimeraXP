# ChimeraXP 0.7: kontrakty i granice reworku

Wydanie przenosi sprawdzany wcześniej patrol do osobnego modułu, łączy go z przebudowanym wykonawcą Tacticusa i wdraża zaakceptowany wariant zwięzłego HUD-u. Nie wymaga modyfikacji repozytoriów oficjalnej Chimery ani ChimeraVIP.

## Moduły

| Moduł | Własność |
|---|---|
| `engine` | Profile `autoexp`, patrol, wybór celu, ruch awaryjny, łupy i handel |
| `tactics_model` | Czysta normalizacja i propozycje manewrów; pochodzenie: Tacticus NG beta.15 |
| `tactics` | Zgoda AUTO, kanały, świeżość danych, pojedyncza próba, potwierdzenia i ręczne przejęcie |
| `integration` | Odczyt znanych konfliktów z oficjalnej paczki i starych dodatków |
| `hud` | Etykiety Geyser, menu, obsługa kliknięć, zapis układu i rezerwacja marginesu konsoli |
| `hud_bar` | Rozmieszczenie przycisków, stan wyprawy, alarmy i drugi rząd taktyczny |
| `init` | Złożenie modułów i wspólne punkty sterowania |

`build.py` tworzy samowystarczalną wtyczkę dla istniejącego instalatora jednoplikowego. Cache modułów dotyczy wyłącznie pojedynczego załadowania wygenerowanego pliku; ponowne załadowanie nie używa starego `require` cache.

## Przepływ

Od 0.7.0-beta.54 górna belka **Dowódca** ma stałe kolumny. Fazę i czas lub piętro wyświetla po lewej. Pod nazwą terenu rezerwuje miejsce na komunikat, także przy alarmie HP, ciemności i odwrocie. Rozmiar zależy wyłącznie od wymiarów okna i ustawienia profilu. Sterowanie jest rozmieszczane od prawej, zanim skrócone zostaną długie nazwy. Przy szerokości poniżej 540 px sterowanie zajmuje osobny wiersz o wysokości 36 px.

Profil zapisuje `hud.layout` jako `commander` (domyślnie 64 px) albo `compact` (44 px). Poprzedni jawny wybór `expedition` zachowuje 44 px, a `tactical` zachowuje 64 px. W oknach niższych niż 300 px belka tymczasowo zagęszcza wiersze bez nadpisywania preferencji. HUD zaczyna się przy `y=0` i rezerwuje większą z dwóch wartości — zastany margines lub wysokość belki. Polecenie `/exp hud diagnoza` pokazuje układ, wysokość i marginesy.

**Drużyna** zawiera role i opcje jednostek. **Taktyka** grupuje osiem przełączników globalnych. Otwarcie menu pozostawia ochronę w dotychczasowym stanie. Alarm HP prowadzi do Taktyki, komunikat o odwrocie do Sesji, a **⋯** zapewnia dostęp do ustawień i innych menu.

Przy zamkniętym menu HUD pobiera `patrol.hud_status()` i `tactics.status()`. Dzięki temu kolejne sekundy zegara nie wymagają kopiowania tras i dziennika ani tworzenia wierszy drużyny. Każda etykieta Geyser ma jeden zarejestrowany callback, który wywołuje bieżącą akcję widocznego elementu. Zmiana strony menu może więc przypisać istniejącej etykiecie inną funkcję.

Menu Expowiska pobiera przez `nearest_profiles(3)` trzy najbliższe osiągalne profile. Koszt to najkrótsze dojście do dowolnej znanej lokacji trasy według `walker.cost`, bez poruszania postacią. Nieznane i nieosiągalne tereny pozostają dostępne w osobnym oknie pełnej listy, posortowanym po nazwie i podzielonym na strony. Odległości buforujemy do zmiany lokacji lub ponownego otwarcia zakładki. Jeden wiersz obejmuje wybór terenu, liczbę lokacji, odległość i oddzielnie klikalny przełącznik zarobku; wybranie terenu nie uruchamia automatyki.

Patrol wybiera cel i trasę. Taktyka podczas aktywnej wyprawy może działać tylko w fazie `COMBAT`; podczas ręcznej gry może pracować samodzielnie. Przejście do powrotu, handlu, ruchu albo pauzy odbiera jej możliwość nowych manewrów. UI i aliasy korzystają z tych samych walidowanych operacji.

To celowo mały koordynator zakresów działania, a nie ogólny menedżer wszystkich skryptów Mudleta. Nie przechwytuje `_G.send`. Obce automaty muszą być wyłączone, gdy wykryty konflikt uniemożliwia zachowanie jednego właściciela ruchu lub celu.

Taktyka ma jedną próbę w toku. Zbiorowa komenda nadal może objąć kilka osób, ale rezerwuje odpowiednie lokalne kanały. Brak potwierdzenia nie oznacza sukcesu. Wygaśnięcie oczekiwania nie zeruje odstępu manewru. Zewnętrzny manewr postaci wyłącza jej kanał; ponowne zezwolenie ustawia się w menu jednostki. Ręczne rozkazy pachołków nie wyłączają ich kanałów: wprowadzają 15 s przerwy dla osłony albo koncentracji celu. Adresat jest rozpoznawany po bieżącym ID lub jednoznacznej nazwie; nierozpoznany adresat blokuje chwilowo oba pachołki. Rozkaz zbiorowy rezerwuje również wspólny kanał rozkazów. Polecenia ekwipunku i stanu nie tworzą blokady taktycznej. Własne rozkazy wykonawcy nie są rozpoznawane jako ręczne.

W zadaniu Automatycznie pachołek już walczący z innym wrogim NPC wspiera aktualny cel postaci przez `parozkaz ID wesprzyj`. Nie rozpoczyna to walki bezczynnego pachołka; jawne zadanie Wspieraj mój cel zachowuje dotychczasową zgodę na rozpoczęcie wsparcia. Osłony wyprzedzają koncentrację. Wymagane są bieżące dane PvE, zdrowie i gotowość uczestników. Wspólny atak drużyny nadal wymaga opcji `team_orders` i `team_broadcast`, prowadzenia i gotowości wszystkich adresatów; gdy nie jest dozwolony, bezpieczne wsparcie pojedynczego pachołka pozostaje dostępne. Potwierdzenie koncentracji pochodzi z relacji walki, a nie z samego wysłania rozkazu.

## Dane i stan

Po zakończeniu walki brak przeciwnika nie dowodzi pozostawienia ciała. W trybie zarobkowym liczymy fizyczne ciała. Odpowiedź „Nie widzisz tu niczego takiego.” jest traktowana jako zero wyłącznie podczas aktywnego oczekiwania na własne `policz ciala`, w tej samej lokacji. Po odejściu przeciwnika bez ciała nie wykonujemy `wez ... z N. ciala`; standardowe odkładanie uszkodzonego sprzętu i oczekiwanie na wagę pozostają częścią zakończenia cyklu. Brak odpowiedzi przez 5 s nadal pauzuje automat.

- `snapshot()` zwraca kopię profili, wybranego profilu, sesji i logu. Widok nie otrzymuje mutowalnych tabel silnika.
- `request(name, arg)` wywołuje zarejestrowaną operację patrolu i respektuje jej walidację; stare aliasy pozostają obsługiwane.
- `set_economy(key, enabled)` zmienia tylko dany profil, gdy wyprawa jest zatrzymana lub w pauzie.
- Przycisk **Stop** i `/exp stop` zatrzymują wyprawę, zachowując stan ochrony. `stop_all()` dodatkowo wyłącza taktykę.
- Rola jest przypisana do ID, nazwy i typu. Callback GUI przekazuje oczekiwaną tożsamość; zmiana jednostki pod ID nie dziedziczy kliknięcia starego wiersza.
- Ustawienia `profiles`, `selected`, `verbosity` pozostają w przestrzeni `autoexp`. Role i opcje znajdują się w `autoexp:tactics`, wygląd w `autoexp:hud`.
- Przy pierwszym uruchomieniu dostępna konfiguracja `tacticus_ng:config` jest normalizowana i kopiowana do nowej przestrzeni. Stan AUTO oraz pending/cooldowny nie są importowane. Zachowany stary zapis pozwala na ręczny powrót do wcześniejszej wtyczki.
- Konfiguracja wczytanego profilu jest normalizowana, aby uzupełnić brakujące pola reguł wcześniejszych wydań. Nie zmienia to trasy gracza ani mapy Mudleta.
- Czas sesji obejmuje aktywną wyprawę, w tym handel i regenerację; pauza go nie zwiększa. Jest to czas sesyjny, nie historia utrzymywana pomiędzy restartami.

## Zmiany względem Tacticus NG beta.15

Usunięto parę równoległych prób zasłony dla tego samego chronionego i napastnika. Następna decyzja zapada po wyniku albo upływie oczekiwania, przy zachowaniu lokalnych blokad. Fallback głównego tanka sprawdza politykę, zdrowie i udział w automatyce; nie wybiera Supporta. Rozkaz zbiorowej ochrony postaci ma formę `rozkaz druzynie zaslonic ciebie`, zgodną z oficjalnym `/rz @` w analizowanej paczce. Rozkazy zbiorowe pozostają domyślnie wyłączone.

Zachowano czystą logikę planera: konserwatywny odczyt HP, ograniczenia obciążenia, jawne zadania pachołków, role, priorytety ochrony i warunki PvE. Nie dodano nieudokumentowanych wzorów na pancerz ani skuteczność zasłony.

## Granice zgodności

Stabilne odczyty GMCP są pobierane przez oficjalne `ctx:use("gmcp")`. Deklarowane zależności patrolu pozostają `gmcp`, `mapper`, `walker`, `locations`. Część kontroli zgodności wymaga odczytu konfiguracji i statusów loadera; te miejsca są izolowane w `integration.lua`, ponieważ nie są ogólnym stabilnym publicznym API.

Jeżeli któryś znany moduł istnieje, ale zgłasza błąd odczytu, uruchomienie jest blokowane. W środowisku bez aplikacji Chimery (testy kontraktów) brak informacji o tych modułach nie oznacza ich aktywności. Nie twierdzimy, że integracja wykrywa dowolną obcą wtyczkę.

Przeładowanie i rozłączenie wyłączają taktykę i patrol. Stare callbacki po sprzątnięciu nie mogą ponownie rozpocząć zadania. Górny margines jest przywracany tylko wtedy, gdy nadal ma wartość ustawioną przez ten HUD. Zmiana instancji przy tym samym ID świata pauzuje wyprawę i unieważnia kontekst wykonania.

## Ograniczenia wymagające gry i Qt

1. Model zagrożenia wykorzystuje liczbę napastników i procent HP; nie mierzy ich siły ani tempa obrażeń. Nie jest symulacją mechaniki serwera.
2. Okna świeżości 15 s i lokalne blokady 8/15 s są zachowawczymi regułami klienta, nie gwarantowanymi serwerowymi cooldownami.
3. Dane grupy i istot nie dowodzą właściciela NPC. Ponad dwóch kandydatów wstrzymuje niepotwierdzone kanały pachołków. W ustawieniach jednostki gracz może jawnie przypisać własnego NPC do P1/P2; po przypisaniu musi osobno włączyć jego udział. Zapisane potwierdzenie obejmuje ID i nazwę, a nie dowolnego sojusznika. Pełny automatyczny dowód własności wymaga pola właściciela lub dodatkowego kontraktu gry.
4. Zmiana celu napastnika potwierdza efekt, ale nie wyjaśnia całej trwałej relacji `covers`. Przy zbiorowej osłonie potwierdzenie zmiany przynajmniej jednego celu nie oznacza pełnego sukcesu całego szyku.
5. Wykonawca zachowuje jedną próbę naraz. Oczekiwanie do około 3 s może opóźnić decyzję innego kanału. Nie uruchamiamy niezweryfikowanej równoległości pod pozorem poprawy szybkości.
6. Sprzedaż odziedziczona z XP obejmuje bronie i zbroje; prywatny ekwipunek wymaga świadomego przygotowania. Testy nie dowodzą selektywnej sprzedaży ani kwoty przychodu.
7. Litery i numery walki nadal należą do oficjalnego okna Kondycji; HUD nie tworzy konkurującego mapowania oznaczeń.
8. Geometria jest sprawdzana atrapami Geyser, także dla 320 px. Weryfikacja faktycznego fontu, DPI, stosu etykiet i kliknięć Qt wymaga Mudleta.

## Plan próby w Mudlecie

Po kopii profilu i wyłączeniu osobnego Tacticusa: sprawdzić role bez AUTO; wybrać niewielki teren; sprawdzić schronienie i `/exp test`; uruchomić patrol bez zarobku; zweryfikować ręczne przejęcie i STOP. Następnie osobno sprawdzić pojedynczą osłonę i jej wynik w GMCP, a dopiero potem współpracę podczas wyprawy. Handel testować na przygotowanym ekwipunku. Zbiorowe komendy są ostatnim, osobnym testem.

Przy problemie zapisać: stan XP i taktyki, ID lokacji/instancji, aktualne `Combat.State`, rolę wykonawcy, komendę i odpowiedź gry. Sam komunikat „wysłano” nie potwierdza powodzenia.
