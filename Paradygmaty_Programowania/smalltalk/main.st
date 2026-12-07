"=========================================================================

 Krysztalowa Kula (Smalltalk)
 Maciej Boguslawski, Hubert Kaczynski, Bartosz Zelazko (PARP 26L)

 ========================================================================="

"=========================================================================
 Command - sparsowane polecenie gracza.
 'kind' - okresla rodzaj akcji, 'data' - argument akcji.
========================================================================="
Object subclass: Command [
    | kind data |

    Command class >> kind: aKind [
        ^Command new setKind: aKind data: nil
    ]

    Command class >> kind: aKind data: aData [
        ^Command new setKind: aKind data: aData
    ]

    setKind: aKind data: aData [
        kind := aKind.
        data := aData.
        ^self
    ]

    kind [ ^kind ]
    data [ ^data ]
]

"=========================================================================
 World - opisy swiata gry
========================================================================="
Object subclass: World [

    "stale gry"
    World class >> movementCost [ ^3 ]
    World class >> searchCost   [ ^4 ]
    World class >> startingTime [ ^120 ]
    World class >> horizontalLine [
        ^'========================================'
    ]

    "nazwy pokoi (naglowek wyswietlany przy wejsciu)"
    World class >> roomName: room [
        room = #topOfTower      ifTrue: [^'=== SZCZYT WIEZY ==='].
        room = #middleOfTower   ifTrue: [^'=== SRODEK WIEZY ==='].
        room = #bottomOfTower   ifTrue: [^'=== PARTER WIEZY ==='].
        room = #kitchen         ifTrue: [^'=== KUCHNIA ==='].
        room = #guardQuarters   ifTrue: [^'=== KWATERY STRAZY ==='].
        room = #servantQuarters ifTrue: [^'=== KWATERY SLUZBY ==='].
        room = #workshop        ifTrue: [^'=== WARSZTAT ==='].
        room = #diningHall      ifTrue: [^'=== SALA BIESIADNA ==='].
        room = #courtyard       ifTrue: [^'=== DZIEDZINIEC ==='].
        room = #ballroom        ifTrue: [^'=== SALA BALOWA ==='].
        room = #salon           ifTrue: [^'=== SALON ==='].
        room = #throneRoom      ifTrue: [^'=== SALA TRONOWA ==='].
        room = #stewardOffice   ifTrue: [^'=== BIURO SZAMBELANA ==='].
        room = #dukeOffice      ifTrue: [^'=== BIURO KSIECIA ==='].
        room = #familyQuarters  ifTrue: [^'=== KWATERY RODZINY KSIECEJ ==='].
        room = #dukeBedroom     ifTrue: [^'=== SYPIALNIA KSIECIA ==='].
        room = #astrolabe       ifTrue: [^'=== ASTROLABIUM ==='].
        room = #castleExit      ifTrue: [^'=== WYJSCIE Z ZAMKU ==='].
        ^'=== ??? ==='
    ]

    "klucz tekstowy pokoju (uzywany w komendach typu 'idz X')"
    World class >> roomKey: room [
        room = #topOfTower      ifTrue: [^'szczyt_wiezy'].
        room = #middleOfTower   ifTrue: [^'srodek_wiezy'].
        room = #bottomOfTower   ifTrue: [^'parter_wiezy'].
        room = #kitchen         ifTrue: [^'kuchnia'].
        room = #guardQuarters   ifTrue: [^'kwatery_strazy'].
        room = #servantQuarters ifTrue: [^'kwatery_sluzby'].
        room = #workshop        ifTrue: [^'warsztat'].
        room = #diningHall      ifTrue: [^'sala_biesiadna'].
        room = #courtyard       ifTrue: [^'dziedziniec'].
        room = #ballroom        ifTrue: [^'sala_balowa'].
        room = #salon           ifTrue: [^'salon'].
        room = #throneRoom      ifTrue: [^'sala_tronowa'].
        room = #stewardOffice   ifTrue: [^'biuro_szambelana'].
        room = #dukeOffice      ifTrue: [^'biuro_ksiecia'].
        room = #familyQuarters  ifTrue: [^'kwatery_rodziny'].
        room = #dukeBedroom     ifTrue: [^'sypialnia_ksiecia'].
        room = #astrolabe       ifTrue: [^'astrolabium'].
        room = #castleExit      ifTrue: [^'wyjscie_z_zamku'].
        ^'???'
    ]

    "Wszystkie pokoje (do parsowania nazwy)"
    World class >> allRooms [
        ^#(#topOfTower #middleOfTower #bottomOfTower #kitchen #guardQuarters
           #servantQuarters #workshop #diningHall #courtyard #ballroom
           #salon #throneRoom #stewardOffice #dukeOffice #familyQuarters
           #dukeBedroom #astrolabe #castleExit)
    ]

    "Parsuje string na symbol pokoju (lub zwraca nil)"
    World class >> parseRoom: aString [
        | normalized |
        normalized := aString asLowercase.
        self allRooms do: [:r |
            (self roomKey: r) = normalized ifTrue: [^r]
        ].
        ^nil
    ]

    "przedmioty (nazwy wyswietlane w ekwipunku)"
    World class >> itemName: item [
        item = #crowbar       ifTrue: [^'Lom <lom>'].
        item = #dagger        ifTrue: [^'Sztylet <sztylet>'].
        item = #sharpDagger   ifTrue: [^'Ostry sztylet <ostry_sztylet>'].
        item = #smokeBomb     ifTrue: [^'Bomba dymna (jednorazowa) <bomba_dymna>'].
        item = #candle        ifTrue: [^'Swieczka <swieczka>'].
        item = #gnawedBones   ifTrue: [^'Nadgryzione kosci <nadgryzione_kosci>'].
        item = #smallCoin     ifTrue: [^'Mala moneta <mala_moneta>'].
        item = #dogToy        ifTrue: [^'Pluszowy bobr (zabawka dla psow) <zabawka_dla_psow>'].
        item = #rope          ifTrue: [^'Lina <lina>'].
        item = #cigar         ifTrue: [^'Cygaro (w polowie wypalone) <cygaro>'].
        item = #whiskeyBottle ifTrue: [^'Butelka whiskey (do polowy pelna) <butelka_whiskey>'].
        item = #goldenKey     ifTrue: [^'Zloty klucz <zloty_klucz>'].
        item = #ironKey       ifTrue: [^'Zeliwny klucz <zeliwny_klucz>'].
        item = #crystalBall   ifTrue: [^'*** Krysztalowa kula ***'].
        item = #maidOutfit    ifTrue: [^'Stroj pokojowki (zalozony) <stroj_pokojowki>'].
        item = #sunMedallion  ifTrue: [^'Medalik z wizerunkiem slonca <medalik_slonce>'].
        ^'???'
    ]

    "Czysta nazwa wyswietlana (bez czesci '<klucz>') (uzywana w komunikatach o braku mozliwosci uzycia przedmiotu)"
    World class >> itemDisplayName: item [
        | full bracketIdx |
        full := self itemName: item.
        bracketIdx := full indexOf: $<.
        bracketIdx = 0 ifTrue: [^full].
        "bracketIdx - 2 (jako ze pomijamy '<' oraz spacje przed nim)"
        ^full copyFrom: 1 to: bracketIdx - 2
    ]

    "Klucz tekstowy (uzywany w komendach 'uzyj X')"
    World class >> itemKey: item [
        item = #crowbar       ifTrue: [^'lom'].
        item = #dagger        ifTrue: [^'sztylet'].
        item = #sharpDagger   ifTrue: [^'ostry_sztylet'].
        item = #smokeBomb     ifTrue: [^'bomba_dymna'].
        item = #candle        ifTrue: [^'swieczka'].
        item = #gnawedBones   ifTrue: [^'nadgryzione_kosci'].
        item = #smallCoin     ifTrue: [^'mala_moneta'].
        item = #dogToy        ifTrue: [^'zabawka_dla_psow'].
        item = #rope          ifTrue: [^'lina'].
        item = #cigar         ifTrue: [^'cygaro'].
        item = #whiskeyBottle ifTrue: [^'butelka_whiskey'].
        item = #goldenKey     ifTrue: [^'zloty_klucz'].
        item = #ironKey       ifTrue: [^'zeliwny_klucz'].
        item = #crystalBall   ifTrue: [^'krysztalowa_kula'].
        item = #maidOutfit    ifTrue: [^'stroj_pokojowki'].
        item = #sunMedallion  ifTrue: [^'medalik_slonce'].
        ^'???'
    ]

    World class >> allItems [
        ^#(#crowbar #dagger #sharpDagger #smokeBomb #candle #gnawedBones
           #smallCoin #dogToy #rope #cigar #whiskeyBottle #goldenKey
           #ironKey #crystalBall #maidOutfit #sunMedallion)
    ]

    "Parsuje string na symbol przedmiotu (lub nil)"
    World class >> parseItem: aString [
        | normalized |
        normalized := aString asLowercase.
        self allItems do: [:i |
            (self itemKey: i) = normalized ifTrue: [^i]
        ].
        ^nil
    ]

    "opis pokoju (zalezny od stanu gry)"
    World class >> describeRoom: room state: gs [
        room = #topOfTower ifTrue: [
            ^#('Pokoj oswietlony jedynie przez swiatlo ksiezyca wdzierajace sie przez okno,'
               'z ktorego skorzystales. Pelen zakurzonych rupieci i antykow.')
        ].
        room = #middleOfTower ifTrue: [
            ^self describeMiddleOfTower: gs
        ].
        room = #bottomOfTower ifTrue: [
            ^#('Pokoj oswietlony jedynie przez swiatlo ksiezyca padajace przez samotna'
               'krate w scianie. Zauwazasz drzwi prowadzace do glownej czesci zamku.')
        ].
        room = #kitchen ifTrue: [
            ^self describeKitchen: gs
        ].
        room = #guardQuarters ifTrue: [
            ^#('Natychmiast po wejsciu zostajesz zauwazony przez straze, ktore porzucaja'
               'swoja gre w pokera i rzucaja sie w twoja strone!'
               'Nie ma czasu na ucieczke, byc moze jest cos co cie uratuje...')
        ].
        room = #servantQuarters ifTrue: [
            ^#('Zwykly pokoj sluzby z typowym wyposazeniem, ktore pozwala na utrzymanie'
               'porzadku w calym zamku.')
        ].
        room = #workshop ifTrue: [
            ^#('Prosty warsztat, ktorego sluzba uzywa do naprawiania przedmiotow'
               'codziennego uzytku. Jedna sciana zawiera liczne polki z narzedziami'
               'takimi jak mlotki, pily czy obcegi. Pod druga sciana znajduja sie'
               'sprzety do wytwarzania tkanin i znaczna ilosc lnu.')
        ].
        room = #diningHall ifTrue: [
            ^#('Piekne i reprezentatywne pomieszczenie. Podloge pokrywaja drogo wyszywane'
               'dywany, a na scianach wisza trofea wojenne oraz dziela sztuki. Na srodku'
               'rozciaga sie dlugi solidny stol pelny resztek po jakiejs hucznej uczcie.'
               'Nawet resztki sa tak przepelnione przepychem, ze przyciagaja twoj wzrok.')
        ].
        room = #courtyard ifTrue: [
            ^#('Dziedziniec zamkowy jest przyozdobiony licznymi krzewami i drzewami.'
               'Na srodku stoi fontanna. W oddali widac potezna brame zamkowa.')
        ].
        room = #ballroom ifTrue: [
            ^#('Wchodzisz do ogromnej sali balowej. Sadzac po licznych dekoracjach'
               'jeszcze za dnia odbywal sie tu bal. W rogu tej ogromnej i wystawnej'
               'sali slyszysz ciche szlochanie. Gdy podchodzisz blizej widzisz mloda'
               'kobiete w sukni balowej, ktora placze. Jej rozpacz jest tak wielka,'
               'ze zdecydowanie nie udalo jej sie ciebie zauwazyc.')
        ].
        room = #salon ifTrue: [
            ^#('Wystawny salon w zamku ksiecia. Pod scianami znajduja sie wysokie'
               'az po sam sufit regaly z ksiazkami. Na srodku znajduja sie kanapy'
               'i stoly. Na stolach leza liczne ksiazki, czesc z nich jest otwarta.'
               'Twoja uwage przykuwaja dwie dziwnie wystajace z regalu ksiazki -'
               'jedna w kolorze niebieskim, a druga w kolorze czerwonym.')
        ].
        room = #throneRoom ifTrue: [
            ^#('Wchodzisz do majestatycznej sali tronowej. Na podwyzszeniu stoi'
               'imponujacy tron zdobiony zlotymi ornamentami. Na oparciu tronu'
               'wyryte jest slonce - herb rodu Leitdorf. Sciany pokrywaja arrasy'
               'przedstawiajace historyczne bitwy. Sala jest pusta i cicha.')
        ].
        room = #stewardOffice ifTrue: [
            (gs hasFlag: #stewardNeutralized) ifTrue: [
                ^#('Pomieszczenie pelne papierologii z wyznaczona strefa sypialna.'
                   'Szambelan zostal zneutralizowany i nie stanowi juz zagrozenia.')
            ].
            ^#('Pomieszczenie pelne papierologii z wyznaczona strefa sypialna.'
               'Po jego obrebie chodzi szlachcic ubrany w szaty nadwornego urzednika.'
               'Zdaje sie on miec zamkniete oczy i mowic do siebie.'
               'Czyzby lunatykowal?')
        ].
        room = #dukeOffice ifTrue: [
            ^#('Ksiazecy gabinet jest jednym z najwystawniejszych pomieszczen w calym'
               'zamku. Sciany zdobia liczne gobeliny przedstawiajace rodowe herby.'
               'Na wejsciu ustawiono zbroje rycerskie. W centralnej czesci pomieszczenia'
               'znajduje sie potezne debowe biurko, na ktorym znajduja sie liczne papiery'
               'i kilka roznych ksiazek. Na biurku znajduje sie takze pusta popielniczka.'
               'Nie jest to jednak zwykla popielniczka - jest to bardzo misternie zrobiony'
               'krysztal, w ktorym wyryte sa liczne symbole.')
        ].
        room = #familyQuarters ifTrue: [
            ^self describeFamilyQuarters: gs
        ].
        room = #dukeBedroom ifTrue: [
            ^self describeDukeBedroom: gs
        ].
        room = #astrolabe ifTrue: [
            ^self describeAstrolabe: gs
        ].
        room = #castleExit ifTrue: [^#()].
        ^#('(brak opisu)')
    ]

    "Opis srodka wiezy (zalezny od oswietlenia i znalezienia zapadni)"
    World class >> describeMiddleOfTower: gs [
        | result lit cleared found |
        lit     := gs hasFlag: #lightedMiddleTower.
        cleared := gs hasFlag: #trapdoorCleared.
        found   := gs hasFlag: #trapdoorFound.
        result := OrderedCollection new.
        lit ifTrue: [
            result add: 'Ciemny pokoj, teraz rozswietlony plomieniem twojej swieczki.'.
            result add: 'Widzisz pelno nieuzywanych juz mebli. Kazdy element wyglada'.
            result add: 'jakby byl wart fortune, a jednak marnuje sie w tej sali.'
        ] ifFalse: [
            result add: 'Ciemny pokoj, pelny nieuzywanych juz mebli. Kazdy element wyglada'.
            result add: 'jakby byl wart fortune, a jednak marnuje sie w tej ciemnej sali.'.
            result add: 'Jest zbyt ciemno, zeby cokolwiek dokladnie obejrzec.'
        ].
        cleared ifTrue: [
            result add: 'Na podlodze widzisz odgruzowana zapadnie prowadzaca na dol.'
        ] ifFalse: [
            found ifTrue: [
                result add: 'Na podlodze widzisz przysypana meblami zapadnie. Wymaga odgruzowania.'
            ]
        ].
        ^result asArray
    ]

    "Opis kuchni (zalezny od stanu strazy)"
    World class >> describeKitchen: gs [
        | result alerted |
        alerted := gs hasFlag: #guardsAlerted.
        result := OrderedCollection new.
        result add: 'Pomieszczenie, w ktorym jest malo przestrzeni - wszedzie stoja blaty,'.
        result add: 'kuchenki i paleniska, a na nich przerozne przybory kuchenne i artykuly'.
        result add: 'spozywcze. Zdaje sie, ze o tej nocnej porze nikt nie pracuje w kuchni.'.
        alerted ifTrue: [
            result add: 'Zza drzwi kwatery strazy dobiega cisza - straznicy najwyrazniej'.
            result add: 'sa wciaz zaalarmowani po ostatnim incydencie.'
        ] ifFalse: [
            result add: 'Slychac natomiast, ze zza drzwi oznaczonych symbolem halabardy'.
            result add: 'dobiegaja dzwieki hulanki - straznicy graja w karty.'.
            result add: 'Lepiej zeby cie nie uslyszeli...'
        ].
        ^result asArray
    ]

    "Opis kwater rodziny (zalezny od stanu psow)"
    World class >> describeFamilyQuarters: gs [
        | result calmed |
        calmed := gs hasFlag: #dogsCalmed.
        result := OrderedCollection new.
        result add: 'Izbe rozswietla lekko lagodne swiatlo ksiezyca widocznego za oknem.'.
        result add: 'W powietrzu unosi sie zapach drogich perfum.'.
        calmed ifTrue: [
            result add: 'Psy sa zajete i nie zwracaja na ciebie uwagi.'
        ] ifFalse: [
            result add: 'Cisze co jakis czas przerywa dzwiek dobiegajacy z glebi komnaty.'.
            result add: 'Tam, zaraz obok zdobnego loza z baldachimem, lypie na ciebie'.
            result add: 'para slepii sliniaccych sie psow. Zauwazaja cie i zaczynaja'.
            result add: 'cicho warczec. Nie wygladaja na zadowolone...'
        ].
        ^result asArray
    ]

    "Opis sypialni ksiecia (zalezny od stanu ksiecia)"
    World class >> describeDukeBedroom: gs [
        | result |
        result := OrderedCollection new.
        (gs hasFlag: #dukeAsleep) ifTrue: [
            result add: 'Sypialnia ksiecia jest cicha. Ksiaze spi twardo w swoim lozu,'.
            result add: 'najwyrazniej pijany od whiskey. Nic go teraz nie obudzi.'
        ] ifFalse: [
            result add: 'Sypialnia ksiecia nie jest cichym miejscem. Z jednej strony odwrocony'.
            result add: 'tylem do ciebie stoi ksiaze, ktory z calej sily uderza co chwila'.
            result add: 'mieczem w drewniana kukle. Po przeciwnej stronie sali ustawione jest'.
            result add: 'jego loze, przy ktorym stoi stolik nocny z kielichem i dzbankiem.'.
            result add: 'Jesli nie dasz sie zauwazyc zajetemu ksieciu, to moze nie wzbudzisz'.
            result add: 'zadnych podejrzen...'
        ].
        ^result asArray
    ]

    "Opis astrolabium (z lina lub bez)"
    World class >> describeAstrolabe: gs [
        | result |
        result := OrderedCollection new.
        result add: 'Pomieszczenie to, w przeciwienstwie do innych w zamku, nie jest zbudowane'.
        result add: 'na planie prostokata, lecz jest oparte na okregu. Na scianach wisza liczne'.
        result add: 'przyrzady sluzace prawdopodobnie do prowadzenia obliczen i obserwacji'.
        result add: 'astronomicznych. W srodkowej czesci pomieszczenia znajduje sie gigantyczny'.
        result add: 'model ukladu slonecznego.'.
        (gs hasFlag: #ropeAttached) ifTrue: [
            result add: 'Z okna zwisa lina, gotowa do zjazdu na dol.'
        ].
        ^result asArray
    ]

    "wyjscia z danego pokoju"
    " allExitsRaw to kompletna lista (lacznie z zablokowanymi) - zwraca OrderedCollection par {cel. blokada} (blokada = nil gdy mozna przejsc, lub string z komunikatem dlaczego nie mozna)"
    World class >> allExitsRaw: room state: gs [
        | exits |
        exits := OrderedCollection new.
        room = #topOfTower ifTrue: [
            exits add: (Array with: #middleOfTower with: nil)
        ].
        room = #middleOfTower ifTrue: [
            exits add: (Array with: #topOfTower with: nil).
            (gs hasFlag: #trapdoorCleared)
                ifTrue: [exits add: (Array with: #bottomOfTower with: nil)]
                ifFalse: [exits add: (Array with: #bottomOfTower
                                           with: 'Nie mozesz sie stad dostac na dol. Przejscie jest zablokowane.')]
        ].
        room = #bottomOfTower ifTrue: [
            exits add: (Array with: #kitchen with: nil).
            exits add: (Array with: #middleOfTower with: nil)
        ].
        room = #kitchen ifTrue: [
            exits add: (Array with: #bottomOfTower with: nil).
            exits add: (Array with: #servantQuarters with: nil).
            exits add: (Array with: #diningHall with: nil).
            (gs hasFlag: #guardsAlerted)
                ifTrue: [exits add: (Array with: #guardQuarters
                                           with: 'Po ostatnim incydencie ze straznikami nie odwazysz sie tam wchodzic.')]
                ifFalse: [exits add: (Array with: #guardQuarters with: nil)]
        ].
        room = #servantQuarters ifTrue: [
            exits add: (Array with: #kitchen with: nil).
            exits add: (Array with: #courtyard with: nil).
            exits add: (Array with: #workshop with: nil)
        ].
        room = #workshop ifTrue: [
            exits add: (Array with: #servantQuarters with: nil)
        ].
        room = #diningHall ifTrue: [
            exits add: (Array with: #courtyard with: nil).
            exits add: (Array with: #stewardOffice with: nil).
            exits add: (Array with: #ballroom with: nil).
            exits add: (Array with: #kitchen with: nil)
        ].
        room = #courtyard ifTrue: [
            exits add: (Array with: #diningHall with: nil).
            exits add: (Array with: #servantQuarters with: nil).
            (gs hasFlag: #gateOpen)
                ifTrue: [
                    (gs has: #crystalBall)
                        ifTrue: [exits add: (Array with: #castleExit with: nil)]
                        ifFalse: [exits add: (Array with: #castleExit
                                                  with: 'Mozesz wyjsc, ale nie masz jeszcze krysztalowej kuli! Nie mozesz wrocic z pustymi rekami.')]
                ]
                ifFalse: [exits add: (Array with: #castleExit
                                           with: 'Brama jest zamknieta na klucz. Potrzebujesz kluczy do bramy.')]
        ].
        room = #ballroom ifTrue: [
            exits add: (Array with: #diningHall with: nil).
            exits add: (Array with: #salon with: nil)
        ].
        room = #salon ifTrue: [
            exits add: (Array with: #ballroom with: nil).
            exits add: (Array with: #throneRoom with: nil).
            (gs hasFlag: #officeDoorOpen)
                ifTrue: [exits add: (Array with: #dukeOffice with: nil)]
                ifFalse: [exits add: (Array with: #dukeOffice
                                           with: 'Drzwi do biura ksiecia sa zamkniete na klucz.')]
        ].
        room = #throneRoom ifTrue: [
            exits add: (Array with: #salon with: nil)
        ].
        room = #stewardOffice ifTrue: [
            exits add: (Array with: #diningHall with: nil).
            exits add: (Array with: #familyQuarters with: nil)
        ].
        room = #dukeOffice ifTrue: [
            exits add: (Array with: #salon with: nil).
            exits add: (Array with: #dukeBedroom with: nil)
        ].
        room = #familyQuarters ifTrue: [
            exits add: (Array with: #stewardOffice with: nil).
            (gs hasFlag: #dogsCalmed)
                ifTrue: [exits add: (Array with: #dukeBedroom with: nil)]
                ifFalse: [exits add: (Array with: #dukeBedroom
                                           with: 'Psy blokuja przejscie do sypialni ksiecia. Musisz je jakos uspokoic.')]
        ].
        room = #dukeBedroom ifTrue: [
            exits add: (Array with: #familyQuarters with: nil).
            exits add: (Array with: #dukeOffice with: nil).
            exits add: (Array with: #astrolabe with: nil)
        ].
        room = #astrolabe ifTrue: [
            exits add: (Array with: #dukeBedroom with: nil).
            (gs hasFlag: #ropeAttached)
                ifTrue: [
                    (gs has: #crystalBall)
                        ifTrue: [exits add: (Array with: #castleExit with: nil)]
                        ifFalse: [exits add: (Array with: #castleExit
                                                  with: 'Mozesz zjechac po linie, ale nie masz krysztalowej kuli!')]
                ]
                ifFalse: [exits add: (Array with: #castleExit
                                           with: 'Okno jest zbyt wysoko. Potrzebujesz liny zeby sie spuscic.')]
        ].
        ^exits
    ]

    " exitsFrom to wyjscia widoczne dla gracza (ukrywa kwatery strazy gdy zaalarmowane)"
    World class >> exitsFrom: room state: gs [
        | all guardsAlerted |
        all := self allExitsRaw: room state: gs.
        guardsAlerted := gs hasFlag: #guardsAlerted.
        ^all reject: [:pair |
            (room = #kitchen) and: [(pair at: 1) = #guardQuarters and: [guardsAlerted]]
        ]
    ]

    "Sprawdza czy mozna przejsc do podanego pokoju z aktualnego"
    "Zwraca nil (mozna) lub komunikat-string (nie mozna)"
    World class >> canMoveFrom: here to: target state: gs [
        | exits |
        exits := self allExitsRaw: here state: gs.
        exits do: [:pair |
            (pair at: 1) = target ifTrue: [
                ^pair at: 2  "nil = mozna, string = blokada"
            ]
        ].
        ^'Nie mozesz stad przejsc do: ', (self roomKey: target)
    ]

    "Czy pokoj mozna przeszukac?"
    World class >> canSearch: room state: gs [
        room = #topOfTower      ifTrue: [^true].
        room = #middleOfTower   ifTrue: [^gs hasFlag: #lightedMiddleTower].
        room = #kitchen         ifTrue: [^true].
        room = #servantQuarters ifTrue: [^true].
        room = #workshop        ifTrue: [^true].
        room = #diningHall      ifTrue: [^true].
        room = #courtyard       ifTrue: [^true].
        room = #ballroom        ifTrue: [^true].
        room = #salon           ifTrue: [^true].
        room = #stewardOffice   ifTrue: [^true].
        room = #familyQuarters  ifTrue: [^gs hasFlag: #dogsCalmed].
        room = #dukeBedroom     ifTrue: [^gs hasFlag: #dukeAsleep].
        ^false
    ]

    "Lista akcji specjalnych dostepnych w pokoju (zwraca OrderedCollection par {akcja_klucz. opis_dla_uzytkownika})"
    World class >> additionalActions: room state: gs [
        | actions |
        actions := OrderedCollection new.

        room = #topOfTower ifTrue: [
            actions add: (Array with: 'wyjdz_oknem'
                                with: 'wyjdz_oknem.        - Wyjdz oknem (opusc zamek)')
        ].

        room = #kitchen ifTrue: [
            (gs hasFlag: #guardsApproaching) ifTrue: [
                actions add: (Array with: 'ukryj_w_kotle'
                                    with: 'ukryj_w_kotle.      - Ukryj sie w kotle (0 min)').
                actions add: (Array with: 'ukryj_pod_stolem'
                                    with: 'ukryj_pod_stolem.   - Ukryj sie pod stolem (0 min)').
                actions add: (Array with: 'ukryj_w_piecu'
                                    with: 'ukryj_w_piecu.      - Ukryj sie w piecu (0 min)')
            ]
        ].

        room = #servantQuarters ifTrue: [
            (gs hasFlag: #maidOutfitWorn) ifFalse: [
                actions add: (Array with: 'ubierz_stroj'
                                    with: 'ubierz_stroj.       - Ubierz stroj pokojowki (2 min)')
            ]
        ].

        room = #workshop ifTrue: [
            (gs has: #rope) ifFalse: [
                actions add: (Array with: 'plec_line'
                                    with: 'plec_line.          - Dokoncz plecenie liny (4 min)')
            ].
            ((gs has: #dagger) and: [(gs hasFlag: #daggerSharpened) not]) ifTrue: [
                actions add: (Array with: 'naostrz_sztylet'
                                    with: 'naostrz_sztylet.    - Naostrz sztylet (3 min)')
            ]
        ].

        room = #diningHall ifTrue: [
            actions add: (Array with: 'skosztuj_jedzenie'
                                with: 'skosztuj_jedzenie.  - Skosztuj jedzenia ze stolu (3 min)').
            actions add: (Array with: 'usiadz_na_tronie'
                                with: 'usiadz_na_tronie.   - Usiadz na tronie (2 min)')
        ].

        room = #courtyard ifTrue: [
            actions add: (Array with: 'usiadz_na_lawce'
                                with: 'usiadz_na_lawce.    - Usiadz na lawce (2 min)').
            actions add: (Array with: 'zobacz_brame'
                                with: 'zobacz_brame.       - Obejrzyj brame zamkowa (2 min)').
            actions add: (Array with: 'spacer_po_ogrodach'
                                with: 'spacer_po_ogrodach. - Przejdz sie po ogrodach (3 min)')
        ].

        room = #ballroom ifTrue: [
            actions add: (Array with: 'porozmawiaj'
                                with: 'porozmawiaj.        - Porozmawiaj z ksiezniczka (5 min)')
        ].

        room = #salon ifTrue: [
            actions add: (Array with: 'wysun_czerwona'
                                with: 'wysun_czerwona.     - Wysun czerwona ksiazke (1 min)').
            actions add: (Array with: 'wysun_niebieska'
                                with: 'wysun_niebieska.    - Wysun niebieska ksiazke (1 min)')
        ].

        room = #dukeOffice ifTrue: [
            actions add: (Array with: 'czytaj_ksiazke'
                                with: 'czytaj_ksiazke.     - Zacznij czytac ksiazke (?? min)')
        ].

        room = #dukeBedroom ifTrue: [
            (gs hasFlag: #dukeAsleep) ifFalse: [
                actions add: (Array with: 'zmierz_sie'
                                    with: 'zmierz_sie.         - Zmierz sie z ksieciem (0 min)')
            ].
            (gs hasFlag: #secretPassageFound) ifTrue: [
                actions add: (Array with: 'uzyj_przejscia'
                                    with: 'uzyj_przejscia.     - Skorzystaj z tajnego przejscia (0 min)')
            ]
        ].

        room = #astrolabe ifTrue: [
            actions add: (Array with: 'zbadaj_merkurego' with: 'zbadaj_merkurego.   - Zbadaj model Merkurego (2 min)').
            actions add: (Array with: 'zbadaj_wenus'     with: 'zbadaj_wenus.       - Zbadaj model Wenus (2 min)').
            actions add: (Array with: 'zbadaj_ziemie'    with: 'zbadaj_ziemie.      - Zbadaj model Ziemi (2 min)').
            actions add: (Array with: 'zbadaj_marsa'     with: 'zbadaj_marsa.       - Zbadaj model Marsa (2 min)').
            actions add: (Array with: 'zbadaj_jowisza'   with: 'zbadaj_jowisza.     - Zbadaj model Jowisza (2 min)').
            actions add: (Array with: 'zbadaj_saturna'   with: 'zbadaj_saturna.     - Zbadaj model Saturna (2 min)').
            actions add: (Array with: 'zbadaj_urana'     with: 'zbadaj_urana.       - Zbadaj model Urana (2 min)').
            actions add: (Array with: 'zbadaj_neptuna'   with: 'zbadaj_neptuna.     - Zbadaj model Neptuna (2 min)').
            actions add: (Array with: 'zbadaj_ksiezyc'   with: 'zbadaj_ksiezyc.     - Zbadaj model Ksiezyca (2 min)').
            actions add: (Array with: 'zbadaj_slonce'    with: 'zbadaj_slonce.      - Zbadaj model Slonca (2 min)')
        ].

        room = #familyQuarters ifTrue: [
            ((gs hasFlag: #dogsCalmed) and: [gs roomSearched: #familyQuarters]) ifTrue: [
                actions add: (Array with: 'kolysanka'
                                    with: 'kolysanka.          - Zaspiewaj kolysanke dzieciom (3 min)')
            ]
        ].

        ^actions
    ]
]

"
Parser (zamienia tekst gracza na Command)
"

Object subclass: Parser [

    Parser class >> parse: rawString [
        | stripped lowered tokens first rest |
        stripped := self stripDot: (self trim: rawString).
        lowered := stripped asLowercase.
        tokens := self tokenize: lowered.

        tokens isEmpty ifTrue: [^Command kind: #empty].

        first := tokens first.
        rest := tokens size > 1
                  ifTrue: [tokens copyFrom: 2 to: tokens size]
                  ifFalse: [#()].

        "Polecenia jednowyrazowe"
        tokens size = 1 ifTrue: [
            (#('rozejrzyj' 'rozejrzyj_sie' 'look' 'l') includes: first)
                ifTrue: [^Command kind: #look].
            (#('przeszukaj' 'search') includes: first)
                ifTrue: [^Command kind: #search].
            (#('ekwipunek' 'inventory' 'i' 'inv') includes: first)
                ifTrue: [^Command kind: #inventory].
            (#('czas' 'time') includes: first)
                ifTrue: [^Command kind: #timeCheck].
            (#('instrukcje' 'pomoc' 'help' 'h' '?') includes: first)
                ifTrue: [^Command kind: #help].
            (#('restart' 'start' 'od_nowa' 'nowa_gra') includes: first)
                ifTrue: [^Command kind: #restart].
            (#('wyjdz' 'quit' 'exit' 'q' 'koniec') includes: first)
                ifTrue: [^Command kind: #quit].
            (self isAllDigits: first) ifTrue: [
                ^Command kind: #answer data: first asNumber
            ].
            "skrot na 'idz X' lub akcja"
            ^self tryRoomOrAction: first rest: #()
        ].

        "Polecenia wielowyrazowe"
        (#('idz' 'go' 'przejdz') includes: first) ifTrue: [
            ^self tryGo: rest
        ].
        (#('uzyj' 'use') includes: first) ifTrue: [
            ^self tryUse: rest
        ].
        (#('odpowiedz' 'odp' 'answer') includes: first) ifTrue: [
            ^self tryAnswer: rest
        ].
        ^self tryRoomOrAction: first rest: rest
    ]

    "Rozpoznawanie argumentu 'idz <pokoj>'"
    Parser class >> tryGo: words [
        | joined room |
        words isEmpty ifTrue: [
            ^Command kind: #unknown data: 'Brak celu dla polecenia ''idz''.'
        ].
        joined := self joinUnderscore: words.
        room := World parseRoom: joined.
        room isNil ifTrue: [
            ^Command kind: #unknown
                     data: 'Nieznany pokoj: ', (self joinSpaces: words)
        ].
        ^Command kind: #go data: room
    ]

    "Rozpoznawanie argumentu 'uzyj <przedmiot>'"
    Parser class >> tryUse: words [
        | joined item |
        words isEmpty ifTrue: [
            ^Command kind: #unknown data: 'Brak celu dla polecenia ''uzyj''.'
        ].
        joined := self joinUnderscore: words.
        item := World parseItem: joined.
        item isNil ifTrue: [
            ^Command kind: #unknown
                     data: 'Nieznany przedmiot: ', (self joinSpaces: words)
        ].
        ^Command kind: #use data: item
    ]

    "Rozpoznawanie argumentu 'odpowiedz N'"
    Parser class >> tryAnswer: words [
        | first |
        words isEmpty ifTrue: [
            ^Command kind: #unknown data: 'Brak numeru odpowiedzi.'
        ].
        first := words first.
        (self isAllDigits: first) ifFalse: [
            ^Command kind: #unknown data: 'Nieprawidlowy numer odpowiedzi: ', first
        ].
        ^Command kind: #answer data: first asNumber
    ]

    "Rozpoznawanie jednoslowowego slowa jako pokoj lub akcje specjalna"
    Parser class >> tryRoomOrAction: token rest: rest [
        | joined room allWords |
        allWords := OrderedCollection new.
        allWords add: token.
        rest do: [:w | allWords add: w].
        joined := self joinUnderscore: allWords.
        room := World parseRoom: joined.
        room notNil ifTrue: [^Command kind: #go data: room].
        ^Command kind: #action data: joined
    ]

    "funkcje pomocnicze: normalizacja tekstu"

    "Obcinanie znakow z poczatku i konca"
    Parser class >> trim: aString [
        | start finish |
        aString isEmpty ifTrue: [^aString].
        start := 1.
        finish := aString size.
        [start <= finish and: [(aString at: start) isSeparator]]
            whileTrue: [start := start + 1].
        [finish >= start and: [(aString at: finish) isSeparator]]
            whileTrue: [finish := finish - 1].
        start > finish ifTrue: [^''].
        ^aString copyFrom: start to: finish
    ]

    "Usuniecie kropki na koncu"
    Parser class >> stripDot: aString [
        aString isEmpty ifTrue: [^aString].
        (aString last = $.) ifTrue: [^aString copyFrom: 1 to: aString size - 1].
        ^aString
    ]

    "Tokenizacja po bialych znakach (zwraca OrderedCollection stringow)"
    Parser class >> tokenize: aString [
        | tokens current ch |
        tokens := OrderedCollection new.
        current := WriteStream on: String new.
        1 to: aString size do: [:i |
            ch := aString at: i.
            ch isSeparator
                ifTrue: [
                    current contents isEmpty ifFalse: [
                        tokens add: current contents.
                        current := WriteStream on: String new
                    ]
                ]
                ifFalse: [current nextPut: ch]
        ].
        current contents isEmpty ifFalse: [tokens add: current contents].
        ^tokens
    ]

    "Sprawdza czy string sklada sie tylko z cyfr"
    Parser class >> isAllDigits: aString [
        aString isEmpty ifTrue: [^false].
        aString do: [:ch | ch isDigit ifFalse: [^false]].
        ^true
    ]

    "Laczy slowa podkresleniami (np. ['sala' 'balowa'] -> 'sala_balowa')"
    Parser class >> joinUnderscore: words [
        | result first |
        words isEmpty ifTrue: [^''].
        result := WriteStream on: String new.
        first := true.
        words do: [:w |
            first ifFalse: [result nextPutAll: '_'].
            result nextPutAll: w.
            first := false
        ].
        ^result contents
    ]

    "Laczy slowa spacjami (do komunikatow bledow)"
    Parser class >> joinSpaces: words [
        | result first |
        words isEmpty ifTrue: [^''].
        result := WriteStream on: String new.
        first := true.
        words do: [:w |
            first ifFalse: [result nextPutAll: ' '].
            result nextPutAll: w.
            first := false
        ].
        ^result contents
    ]
]

"=========================================================================
Dialog - obsluga rozmowy z ksiezniczka Aleksandra (w sali balowej)
Stan rozmowy jest przechowywany w GameState
========================================================================="
Object subclass: Dialog [

    "Rozpoczyna rozmowe (ustawia conversationStage = 0)
    Zwraca tablice komunikatow"
    Dialog class >> startConversation: gs [
        | result |
        gs setConversationStage: 0.
        result := OrderedCollection new.
        result add: 'Podchodzisz do placzacej kobiety...'.
        result add: ''.
        (self dialogPrompt: 0) do: [:line | result add: line].
        ^result asArray
    ]

    "Zwraca tablice linii pytania/opcji dla danego stanu"
    Dialog class >> dialogPrompt: stage [
        stage = 0 ifTrue: [
            ^#('Widzisz przed soba mloda kobiete w eleganckiej sukni balowej.'
               'Ma zaczerwienione od placzu oczy i rozmazany tusz na policzkach.'
               'Siedzi skulona na schodkach estrady, nie zauwazajac cie.'
               ''
               'Wybierz opcje dialogowa:'
               '  odpowiedz 1. - "Wszystko w porzadku? Czemu placzesz?"'
               '  odpowiedz 2. - "Dobry wieczor. Nie spodziewalem sie tu nikogo."'
               '  odpowiedz 3. - "Przepraszam, ze przeszkadzam..."')
        ].
        stage = 1 ifTrue: [
            ^#('"Wiesz, dzisiejszy bal mial byc najwazniejszym wydarzeniem sezonu.'
               'Przyjechala cala okoliczna szlachta, orkiestra grala do bialego rana...'
               'A ja spedzilam caly wieczor pod sciana, bo nikt - absolutnie nikt -'
               'nie chcial ze mna zatanczyc. Wszyscy maja mojego ojca za szalenca,'
               'a ja jestem dla nich corka szalenca. Wiec trzymaja sie z daleka,'
               'jakby szalenstwo bylo zarazliwe."'
               ''
               'Wybierz opcje:'
               '  odpowiedz 1. - "Dlaczego uwazaja twojego ojca za szalenca?"'
               '  odpowiedz 2. - "To rzeczywiscie paskudna sytuacja..."'
               '  odpowiedz 3. - "W takim razie - moge prosic do tanca?"')
        ].
        stage = 3 ifTrue: [
            ^#('"Naprawde? Chcesz ze mna zatanczyc?"'
               'Jej oczy rozjasniaja sie po raz pierwszy tego wieczoru.'
               '"To... to byloby cudowne! A jaki taniec proponujesz?"'
               ''
               'Wybierz taniec:'
               '  odpowiedz 1. - Carolle'
               '  odpowiedz 2. - Walca'
               '  odpowiedz 3. - Pavane'
               '  odpowiedz 4. - Saltarello')
        ].
        stage = 4 ifTrue: [
            ^#('Zaczynacie tanczyc. Wasze kroki odbijaja sie echem w pustej sali.'
               'Aleksandra usmiecha sie - pierwszy raz tego wieczoru naprawde'
               'szczerze. Przez okna wpada blask ksiezyca, oswietlajac parkiet.'
               ''
               'Wybierz temat rozmowy:'
               '  odpowiedz 1. - "Piekna suknia. Pasuje do ciebie."'
               '  odpowiedz 2. - "Swietnie tanczysz."'
               '  odpowiedz 3. - "Cicha noc dzisiaj, prawda?"')
        ].
        ^#()
    ]

    "Obsluguje wybor numerowany w aktywnym dialogu (modyfikuje gs (zmiana stanu lub zakonczenie))"
    Dialog class >> respondInDialog: choice state: gs [
        | stage |
        stage := gs conversationStage.
        stage isNil ifTrue: [
            ^#('Nie prowadzisz teraz zadnej rozmowy.')
        ].

        "Stan 0"
        (stage = 0 and: [choice = 1]) ifTrue: [
            gs setConversationStage: nil.
            ^#('' 'Kobieta podnosi na ciebie zalzawione oczy.'
               '"Prosze, zostaw mnie. Nie chce wspolczucia od obcych."'
               'Odwraca sie plecami. Wyraznie nie ma ochoty na rozmowe.'
               '' '[Rozmowa sie zakonczyla]')
        ].
        (stage = 0 and: [choice = 2]) ifTrue: [
            | result |
            gs setConversationStage: 1.
            result := OrderedCollection new.
            #('' '"Ja... ja tez sie nie spodziewalam, ze tu jeszcze bede o tej porze.'
              'Goscie dawno sie rozjechali, a ja zostalam, bo... coz, nikt nie'
              'raczyl ze mna zatanczyc chocby jednego tanca. Na dodatek kon,'
              'na ktorym przyjechalam, wystraszyl sie psow ojca i uciekl."'
              ''
              '"Jestem Aleksandra, corka ksiecia Leitdorfa, pana tego zamku.'
              'A ty? Zreszta, niewazne. I tak milo, ze ktos w ogole ze mna'
              'rozmawia."'
              '') do: [:l | result add: l].
            (self dialogPrompt: 1) do: [:l | result add: l].
            ^result asArray
        ].
        (stage = 0 and: [choice = 3]) ifTrue: [
            | result |
            gs setConversationStage: 1.
            result := OrderedCollection new.
            #('' 'Kobieta ociera lzy i prostuje sie z godnoscia.'
              '"Nie, nie przeszkadzasz. Wlasciwie to milo spotkac kogos,'
              'kto nie ucieka na moj widok. Jestem Aleksandra."'
              '') do: [:l | result add: l].
            (self dialogPrompt: 1) do: [:l | result add: l].
            ^result asArray
        ].

        "Stan 1(po przedstawieniu)"
        (stage = 1 and: [choice = 1]) ifTrue: [
            gs setConversationStage: nil.
            ^#('' 'Twarz Aleksandry tezeje.'
               '"Wiesz co? Nie chce o nim gadac. Im wiecej o tym mowie,'
               'tym bardziej sie nakrecam. Wybacz, ale chyba chce juz'
               'po prostu zostac sama."'
               '' '[Rozmowa sie zakonczyla]')
        ].
        (stage = 1 and: [choice = 2]) ifTrue: [
            | result |
            result := OrderedCollection new.
            #('' '"Paskudna to malo powiedziane." Aleksandra kreci glowa z gorycza.'
              ''
              '"Moj ojciec... on kiedys byl normalnym wladca. Ale odkad zdobyl'
              'te swoja krysztalowa kule, kompletnie mu odbilo. Zamknal sie'
              'w astrolabium na szczycie zamku i dniami gapi sie w te sfere,'
              'mamroczac cos o ukrytej mocy slonca i sekretach wszechswiata.'
              'Na balu, zamiast rozmawiac o polityce jak przystoi szlachcicowi,'
              'znow zaczal prawic kazania o tej kuli. Goscie pili, smiali sie'
              'za jego plecami... az w koncu ktos nie wytrzymal i mu to powiedzial.'
              'Ojciec wpadl w szal - pewnie teraz albo cwiczy fechtunek na kukle,'
              'zeby sie rozladowac, albo zapil zlosc whiskey i spi tak twardo,'
              'ze nawet jego psy by go nie obudzily."'
              '') do: [:l | result add: l].
            (self dialogPrompt: 1) do: [:l | result add: l].
            ^result asArray
        ].
        (stage = 1 and: [choice = 3]) ifTrue: [
            | result |
            gs setConversationStage: 3.
            result := OrderedCollection new.
            result add: ''.
            (self dialogPrompt: 3) do: [:l | result add: l].
            ^result asArray
        ].

        "Stan 3 (wybor tanca)"
        (stage = 3 and: [choice = 1]) ifTrue: [
            | result |
            result := OrderedCollection new.
            #('' '"Carolle? We dwojke? To taniec grupowy, wygladalibysmy'
              'dosc absurdalnie. Moze cos innego?"'
              '') do: [:l | result add: l].
            (self dialogPrompt: 3) do: [:l | result add: l].
            ^result asArray
        ].
        (stage = 3 and: [choice = 2]) ifTrue: [
            | result |
            gs setConversationStage: 4.
            result := OrderedCollection new.
            #('' 'Aleksandra z wdziekiem podaje ci dlon.'
              'Zaczynacie krecic sie w walcu po pustym parkiecie...'
              '') do: [:l | result add: l].
            (self dialogPrompt: 4) do: [:l | result add: l].
            ^result asArray
        ].
        (stage = 3 and: [choice = 3]) ifTrue: [
            | result |
            gs setConversationStage: 4.
            result := OrderedCollection new.
            #('' 'Aleksandra dyga z gracja i podaje ci reke.'
              'Zaczynacie tanczyc pavane - powoli, dostojnie, po pustej sali...'
              '') do: [:l | result add: l].
            (self dialogPrompt: 4) do: [:l | result add: l].
            ^result asArray
        ].
        (stage = 3 and: [choice = 4]) ifTrue: [
            gs setConversationStage: nil.
            ^#('' '"Saltarello?!" Aleksandra patrzy na ciebie z niedowierzaniem.'
               '"To wiejski skoczek, nie taniec dla dworu! Chyba jednak'
               'nie jestes stad..."'
               'Obrazona Aleksandra odwraca sie i odchodzi w glab sali.'
               '' '[Rozmowa sie zakonczyla]')
        ].

        "Stan 4 (rozmowa podczas tanca - wszystkie opcje koncza dialog)"
        (stage = 4 and: [choice = 1]) ifTrue: [
            gs setConversationStage: nil.
            ^#('' '"Dziekuje." Aleksandra usmiecha sie z nuta smutku.'
               '"Dostalam ja od matki. Mialam do niej pasujacy naszyjnik'
               'z herbem naszego rodu - wiesz, zlote slonce na blekitnym tle.'
               'Gdzies go zgubilam i strasznie zaluje. Byl misternie wykonany,'
               'takie male sloneczko... Chyba wlasnie od tego herbu moj ojciec'
               'ma te swoja obsesje na punkcie slonca."'
               ''
               'Tanczycie razem jeszcze przez dluzsza chwile...'
               '[Rozmowa sie zakonczyla]')
        ].
        (stage = 4 and: [choice = 2]) ifTrue: [
            gs setConversationStage: nil.
            ^#('' '"Naprawde? Dziekuje. Tanca uczono mnie od malego - chyba jedyne,'
               'w czym corka ksiecia mogla sie wykazac. To i szydelkowanie."'
               'Smieje sie cicho i krecicie sie dalej po parkiecie.'
               ''
               'Tanczycie razem jeszcze przez dluzsza chwile...'
               '[Rozmowa sie zakonczyla]')
        ].
        (stage = 4 and: [choice = 3]) ifTrue: [
            gs setConversationStage: nil.
            ^#('' '"Prawda?" Aleksandra rozglada sie po sali z zamysleniem.'
               '"Dziwnie cicho jak na te pore. Zwykle psy ojca ujadaja na cale'
               'gardlo az do switu. A dzis nawet one odpuscily. Tylko ten'
               'blask ksiezyca i my dwoje na parkiecie. Chyba najpiekniejszy'
               'moment tego okropnego wieczoru."'
               ''
               'Tanczycie razem jeszcze przez dluzsza chwile...'
               '[Rozmowa sie zakonczyla]')
        ].

        ^#('Nieprawidlowa opcja. Sprobuj ponownie.')
    ]
]

"=========================================================================
 GameState (obiekt opisujacy aktualny stan gry)
 Zawiera takze metody akcji gracza (handle...), ktore mutuja stan
 i zwracaja kolekcje stringow do wypisania.
========================================================================="
Object subclass: GameState [
    | currentRoom inventory timeLeft searchedRooms flags
      gameActive conversationStage wantsRestart wantsQuit |

    GameState class >> new [
        | g |
        g := super new.
        g init.
        ^g
    ]

    "Stan startowy (szczyt wiezy, 4 przedmioty, 120 minut)"
    init [
        currentRoom := #topOfTower.
        inventory := OrderedCollection new.
        inventory add: #crowbar.
        inventory add: #dagger.
        inventory add: #smokeBomb.
        inventory add: #candle.
        timeLeft := World startingTime.
        searchedRooms := Set new.
        flags := Set new.
        gameActive := true.
        conversationStage := nil.
        wantsRestart := false.
        wantsQuit := false.
        ^self
    ]

    "accessory"
    currentRoom       [ ^currentRoom ]
    inventory         [ ^inventory ]
    timeLeft          [ ^timeLeft ]
    gameActive        [ ^gameActive ]
    conversationStage [ ^conversationStage ]
    wantsRestart      [ ^wantsRestart ]
    wantsQuit         [ ^wantsQuit ]

    "settery (uzywane przez Dialog i petle)"
    setConversationStage: aStage [ conversationStage := aStage ]
    signalRestart [ wantsRestart := true ]
    signalQuit    [ wantsQuit := true ]

    "zapytania o stan"
    has: item [ ^inventory includes: item ]
    hasFlag: f [ ^flags includes: f ]
    roomSearched: r [ ^searchedRooms includes: r ]

    "mutatory niskiego poziomu"
    addFlag: f [ flags add: f. ^self ]
    removeFlag: f [ flags remove: f ifAbsent: []. ^self ]
    addItem: it [
        (inventory includes: it) ifFalse: [inventory add: it].
        ^self
    ]
    removeItem: it [ inventory remove: it ifAbsent: []. ^self ]
    addSearched: r [ searchedRooms add: r. ^self ]

    "koniec gry?"
    gameOver [ gameActive := false. ^self ]

    "Odejmuje czas (jesli gra zakonczyla sie, zwraca komunikat 'kogut zapial')
    (tutorial nie zlicza czasu)"
    decrementTime: n [
        | result |
        result := OrderedCollection new.
        (self hasFlag: #tutorialDone) ifFalse: [^result].
        timeLeft := timeLeft - n.
        timeLeft <= 0 ifTrue: [
            timeLeft := 0.
            self gameOver.
            result add: ''.
            result add: World horizontalLine.
            result add: 'Slyszysz przejmujacy spiew koguta! Zamek zaczyna sie budzic.'.
            result add: 'Sluzba wstaje, straze patroluja korytarze. Nie masz juz dokad uciec.'.
            result add: 'Twoja misja zakonczyla sie niepowodzeniem.'.
            result add: World horizontalLine
        ].
        ^result
    ]

    "wyswietlanie pokoju"

    "pelny opis pomieszczenia (nazwa, opis, czas, wyjscia, akcje, ekwipunek)"
    showRoomFully [
        | result desc acts hasSearch |
        result := OrderedCollection new.
        result add: ''.
        result add: World horizontalLine.
        result add: (World roomName: currentRoom).
        result add: World horizontalLine.

        desc := World describeRoom: currentRoom state: self.
        desc do: [:line | result add: line].

        (self hasFlag: #tutorialDone) ifTrue: [
            result add: '  [Pozostaly czas: ', timeLeft printString, ' min]'
        ].

        result add: ''.
        result add: 'Przejscia:'.
        self formatExits do: [:line | result add: line].

        hasSearch := (self roomSearched: currentRoom) not
                     and: [World canSearch: currentRoom state: self].
        hasSearch ifTrue: [
            result add: 'Przeszukiwanie:'.
            result add: '  przeszukaj.  (', World searchCost printString, ' min)'
        ].

        result add: 'Akcje dodatkowe:'.
        acts := World additionalActions: currentRoom state: self.
        acts isEmpty
            ifTrue: [result add: '  (brak)']
            ifFalse: [
                acts do: [:pair | result add: '  ', (pair at: 2)]
            ].

        result add: 'Ekwipunek:'.
        result add: '  ekwipunek.          - Pokaz ekwipunek'.
        result add: '  uzyj <przedmiot>.   - Uzyj przedmiotu (0 min)'.
        result add: 'Inne:'.
        result add: '  czas.               - Sprawdz pozostaly czas'.
        result add: '  rozejrzyj.          - Rozejrzyj sie ponownie'.
        result add: '  instrukcje.         - Pokaz instrukcje'.
        ^result
    ]

    "Formatuje liste wyjsc do wyswietlenia"
    formatExits [
        | result exits visible toShow sorted gateOpen ropeAttached |
        result := OrderedCollection new.
        currentRoom = #guardQuarters ifTrue: [
            result add: '  Brak - musisz sie wydostac!'.
            ^result
        ].
        exits := World allExitsRaw: currentRoom state: self.
        exits := World exitsFrom: currentRoom state: self.
        exits isEmpty ifTrue: [
            result add: '  (brak)'.
            ^result
        ].

        gateOpen := self hasFlag: #gateOpen.
        ropeAttached := self hasFlag: #ropeAttached.
        visible := exits select: [:pair |
            (pair at: 1) ~= #castleExit or: [gateOpen or: [ropeAttached]]
        ].
        toShow := visible isEmpty ifTrue: [exits] ifFalse: [visible].
        sorted := toShow asSortedCollection: [:a :b |
            (World roomKey: (a at: 1)) < (World roomKey: (b at: 1))
        ].
        sorted do: [:pair |
            result add: '  idz ', (World roomKey: (pair at: 1)),
                       '.  (', World movementCost printString, ' min)'
        ].
        ^result
    ]

    "handlery"

    handleLook [ ^self showRoomFully ]

    handleInventory [
        | result |
        result := OrderedCollection new.
        result add: '=== EKWIPUNEK ==='.
        result add: '<wpisz nazwe przedmiotu w <> by uzyc>'.
        inventory isEmpty
            ifTrue: [result add: '  (pusty)']
            ifFalse: [
                inventory do: [:i | result add: '  - ', (World itemName: i)]
            ].
        result add: '================='.
        ^result
    ]

    handleTimeCheck [
        | result |
        result := OrderedCollection new.
        (self hasFlag: #tutorialDone)
            ifTrue: [result add: ' Pozostaly czas: ', timeLeft printString, ' min']
            ifFalse: [result add: ' Pozostaly czas: ???'].
        ^result
    ]

    "ruch miedzy pokojami"

    handleGo: target [
        | result blockMsg |
        result := OrderedCollection new.
        gameActive ifFalse: [
            result add: 'Gra sie zakonczyla. Wpisz ''restart'' aby zaczac od nowa.'.
            ^result
        ].
        (self hasFlag: #guardsApproaching) ifTrue: [
            result add: 'Straze nadchodza! Nie masz czasu na ucieczke! Musisz sie ukryc!'.
            result add: 'Dostepne akcje: ukryj_w_kotle / ukryj_pod_stolem / ukryj_w_piecu'.
            result add: 'Lub uzyj: uzyj bomba_dymna'.
            ^result
        ].
        (self hasFlag: #stewardAwoken) ifTrue: [
            result add: 'Szambelan na ciebie patrzy! Musisz zareagowac!'.
            result add: 'Uzyj przedmiotu: uzyj sztylet / uzyj bomba_dymna / uzyj lina'.
            ^result
        ].

        blockMsg := World canMoveFrom: currentRoom to: target state: self.
        blockMsg notNil ifTrue: [
            result add: blockMsg.
            ^result
        ].
        ^self moveAndProcess: target
    ]

    "Wykonuje przejscie i obsluguje zdarzenia w nowym pokoju"
    moveAndProcess: target [
        | result tMsg |
        result := OrderedCollection new.
        currentRoom := target.
        tMsg := self decrementTime: World movementCost.
        tMsg do: [:l | result add: l].
        gameActive ifFalse: [^result].
        ^result, (self handleEnterRoom)
    ]

    "Specjalne zdarzenia przy wchodzeniu do pokoju"
    handleEnterRoom [
        currentRoom = #guardQuarters ifTrue: [^self handleGuardQuartersEnter].
        currentRoom = #castleExit    ifTrue: [^self handleVictory].
        (currentRoom = #bottomOfTower and: [(self hasFlag: #visitedBottomOfTower) not])
            ifTrue: [^self handleFirstBottomOfTower].
        ^self showRoomFully
    ]

    "Pierwsze wejscie na parter wiezy - zakonczenie tutorialu (zegar startuje)"
    handleFirstBottomOfTower [
        | result |
        self addFlag: #tutorialDone.
        self addFlag: #visitedBottomOfTower.
        result := OrderedCollection new.
        self showRoomFully do: [:l | result add: l].
        result add: ''.
        result add: '** Zerkniecie na zegarek mowi jasno - masz okolo 2 godziny zanim zamek **'.
        result add: '** zacznie sie budzic. Kazdy ruch kosztuje cenny czas! **'.
        result add: ''.
        ^result
    ]

    "Wejscie do kwater strazy - pulapka. Bez bomby dymnej - przegrana"
    handleGuardQuartersEnter [
        | result desc |
        self addFlag: #guardsAlerted.
        result := OrderedCollection new.
        result add: ''.
        result add: World horizontalLine.
        result add: (World roomName: #guardQuarters).
        result add: World horizontalLine.
        desc := World describeRoom: #guardQuarters state: self.
        desc do: [:l | result add: l].
        (self has: #smokeBomb)
            ifTrue: [
                result add: ''.
                result add: 'Masz bombe dymna! Szybko wpisz: uzyj bomba_dymna'
            ]
            ifFalse: [
                result add: ''.
                result add: World horizontalLine.
                result add: 'Nie masz niczego, czym moglbys sie uratowac!'.
                result add: 'Straze cie pojmaly!'.
                result add: World horizontalLine.
                self gameOver
            ].
        ^result
    ]

    "Zwyciestwo - wyjscie przez brame z krysztalowa kula"
    handleVictory [
        | result |
        self gameOver.
        result := OrderedCollection new.
        result add: ''.
        result add: World horizontalLine.
        result add: '*****************************************************'.
        result add: '*                   WYGRANA!                        *'.
        result add: '*****************************************************'.
        result add: World horizontalLine.
        result add: ''.
        result add: 'Udalo ci sie! Z krysztalowa kula bezpiecznie schowana pod plaszczem'.
        result add: 'wymykasz sie z zamku w ciemnosc nocy. Averheim spi, nie wiedzac'.
        result add: 'ze wlasnie dokonano jednego z najsmielszych wlaman w historii.'.
        result add: ''.
        result add: 'Reginald znika w mroku uliczek, a krysztalowa kula mieni sie'.
        result add: 'delikatnie w swietle ostatnich gwiazd. Zlecenie wykonane.'.
        result add: 'Czeka cie sowita nagroda.'.
        result add: ''.
        result add: 'Pozostaly czas: ', timeLeft printString, ' minut.'.
        result add: ''.
        result add: 'Gratulacje! Ukonczyles gre "Krysztalowa Kula"!'.
        result add: World horizontalLine.
        ^result
    ]

    "Przeszukanie pomieszczenia"

    handleSearch [
        | result tMsg r |
        result := OrderedCollection new.
        gameActive ifFalse: [
            result add: 'Gra sie zakonczyla.'. ^result
        ].
        (self hasFlag: #guardsApproaching) ifTrue: [
            result add: 'Nie masz czasu na przeszukiwanie! Straze nadchodza!'.
            ^result
        ].
        (self hasFlag: #stewardAwoken) ifTrue: [
            result add: 'Nie czas na przeszukiwanie! Szambelan na ciebie patrzy!'.
            ^result
        ].
        (searchedRooms includes: currentRoom) ifTrue: [
            result add: 'Juz przeszukales to pomieszczenie.'.
            ^result
        ].
        (World canSearch: currentRoom state: self) ifFalse: [
            result add: 'Nie mozesz przeszukac tego pomieszczenia.'.
            ^result
        ].

        r := currentRoom.
        searchedRooms add: r.
        tMsg := self decrementTime: World searchCost.
        tMsg do: [:l | result add: l].
        gameActive ifFalse: [^result].
        ^result, (self applySearchEffect: r)
    ]

    "Efekt przeszukania konkretnego pokoju"
    applySearchEffect: room [
        | result |
        result := OrderedCollection new.

        room = #topOfTower ifTrue: [
            result add: ''.
            result add: 'Przeszukujac pokoj, znajdujesz wielki zdobiony herb ksiecia z namalowanym'.
            result add: 'zlota farba sloncem pelnym gniewu. Ciekawe...'.
            result add: ''.
            result add: '** UWAGA: Przeszukiwanie pokoju generuje halas! Badz ostrozny! **'.
            ^result
        ].
        room = #middleOfTower ifTrue: [
            self addFlag: #trapdoorFound.
            result add: ''.
            result add: 'Przy swietle swieczki dostrzegasz przysypana meblami zapadnie w podlodze!'.
            result add: 'Wyglada na to, ze prowadzi na dol. Wymaga odgruzowania.'.
            result add: ''.
            result add: '** UWAGA: Przeszukiwanie generuje halas! Na szczescie tutaj nikogo nie ma. **'.
            ^result
        ].
        room = #kitchen ifTrue: [
            self addItem: #gnawedBones.
            self addFlag: #guardsAlerted.
            self addFlag: #guardsApproaching.
            result add: ''.
            result add: 'Przeszukujac kuchnie, znajdujesz nadgryzione przez psy kosci.'.
            result add: 'Zabierasz je do ekwipunku.'.
            result add: ''.
            result add: '** Nagle slyszysz kroki! Straznicy z kwatery strazy uslyszeli halas **'.
            result add: '** i ida sprawdzic co sie dzieje! Nie masz czasu uciekac do innego **'.
            result add: '** pokoju - musisz sie ukryc TUTAJ! **'.
            result add: ''.
            result add: 'Dostepne akcje:'.
            result add: '  ukryj_w_kotle      - Ukryj sie w kotle'.
            result add: '  ukryj_pod_stolem   - Ukryj sie pod stolem'.
            result add: '  ukryj_w_piecu      - Ukryj sie w piecu'.
            result add: 'Lub uzyj: uzyj bomba_dymna'.
            ^result
        ].
        room = #servantQuarters ifTrue: [
            self addItem: #goldenKey.
            result add: ''.
            result add: 'Przeszukujac pokoj sluzby, znajdujesz klucz w jednej z szuflad.'.
            result add: 'Wyglada, jakby pasowal do drzwi z solidnym zamkiem...'.
            result add: ''.
            result add: '** Przeszukiwanie generuje halas! Miej sie na bacznosci. **'.
            ^result
        ].
        room = #workshop ifTrue: [
            result add: ''.
            result add: 'Przeszukujesz warsztat, ale nie znajdujesz nic ciekawego.'.
            ^result
        ].
        room = #diningHall ifTrue: [
            result add: ''.
            result add: 'Przygladajac sie uwazniej scianom, dostrzegasz gobeliny z herbem slonca...'.
            result add: ''.
            result add: '** Przeszukiwanie generuje halas! **'.
            ^result
        ].
        room = #courtyard ifTrue: [
            self addItem: #smallCoin.
            result add: ''.
            result add: 'Przeszukujac trawe wokol fontanny, znajdujesz mala monete,'.
            result add: 'ktora ktos zgubil. Zabierasz ja.'.
            result add: ''.
            result add: '** Przeszukiwanie generuje halas! **'.
            ^result
        ].
        room = #ballroom ifTrue: [
            result add: ''.
            result add: 'Przeszukujesz sale balowa, ale nie znajdujesz nic uzytecznego.'.
            ^result
        ].
        room = #salon ifTrue: [
            self addItem: #cigar.
            result add: ''.
            result add: 'Przeszukujac ksiazki rozrzucone po pokoju, znajdujesz w polowie'.
            result add: 'wypalone cygaro. Zabierasz je - moze sie przyda.'.
            result add: ''.
            result add: '** Przeszukiwanie generuje halas! **'.
            ^result
        ].
        room = #stewardOffice ifTrue: [
            (self hasFlag: #stewardNeutralized) ifTrue: [
                result add: ''.
                result add: 'Przeszukujesz stosy papierow ale nie znajdujesz nic wartego uwagi.'.
                ^result
            ].
            self addFlag: #stewardAwoken.
            result add: ''.
            result add: 'Przeszukujac biuro, przypadkowo przewracasz stos dokumentow!'.
            result add: 'Halas budzi szambelana z lunatykowania!'.
            result add: ''.
            result add: '"Co?! Kto tu jest?! STRAZE!!" - krzyczy szambelan.'.
            result add: 'Musisz natychmiast zareagowac!'.
            result add: ''.
            result add: 'Szybko! Uzyj przedmiotu: uzyj sztylet / uzyj bomba_dymna / uzyj lina'.
            ^result
        ].
        room = #familyQuarters ifTrue: [
            result add: ''.
            result add: 'Za zaslona znajdujesz spiace w swoich lozeczkach dzieci ksiecia.'.
            result add: 'Spia spokojnie, slodko pochrapujac.'.
            ^result
        ].
        room = #dukeBedroom ifTrue: [
            self addFlag: #secretPassageFound.
            result add: ''.
            result add: 'Przy chrapiacym glosno ksieciu skradasz sie wzdluz sciany.'.
            result add: 'Za jedna z tkanin zdobiacych sciane wyczuwasz palcami'.
            result add: 'ukryte wciecie. Naciskasz - fragment muru odsuwa sie bezglosnie,'.
            result add: 'ukazujac waskie przejscie, ktorym wieje nocnym chlodem.'.
            result add: 'Tajne przejscie prowadzi wprost poza mury zamku!'.
            ^result
        ].
        result add: ''.
        result add: 'Nie znajdujesz nic ciekawego.'.
        ^result
    ]

    "Uzycie przedmiotow"

    handleUse: item [
        | result |
        result := OrderedCollection new.
        gameActive ifFalse: [
            result add: 'Gra sie zakonczyla.'. ^result
        ].
        (self has: item) ifFalse: [
            result add: 'Nie masz tego przedmiotu w ekwipunku.'. ^result
        ].
        ^self useItem: item
    ]

    "Logika 'uzyj X' - przekierowanie do specyficznych metod dla kombinacji (item, room)"
    useItem: item [
        | result |
        "Srodek wiezy"
        (item = #candle and: [currentRoom = #middleOfTower
            and: [(self hasFlag: #lightedMiddleTower) not]]) ifTrue: [
                self addFlag: #lightedMiddleTower.
                ^OrderedCollection new
                    add: 'Zapalasz swieczke. Pomieszczenie rozswietla sie cieplym blaskiem.';
                    add: 'Teraz mozesz dokladnie obejrzec to, co sie tu znajduje.';
                    yourself
        ].
        (item = #crowbar and: [currentRoom = #middleOfTower
            and: [(self hasFlag: #lightedMiddleTower) not]]) ifTrue: [
                ^OrderedCollection new
                    add: 'Jest zbyt ciemno, zeby uzywac lomu. Potrzebujesz swiatla.';
                    yourself
        ].
        (item = #crowbar and: [currentRoom = #middleOfTower
            and: [(self hasFlag: #lightedMiddleTower)
            and: [(self hasFlag: #trapdoorFound) not]]]) ifTrue: [
                ^OrderedCollection new
                    add: 'Machasz lomem w ciemnosci, ale nie wiesz czego szukac.';
                    add: 'Moze powinienes najpierw przeszukac pomieszczenie?';
                    yourself
        ].
        (item = #crowbar and: [currentRoom = #middleOfTower
            and: [(self hasFlag: #trapdoorFound)
            and: [(self hasFlag: #trapdoorCleared) not]]]) ifTrue: [
                self addFlag: #trapdoorCleared.
                ^OrderedCollection new
                    add: 'Chwytasz lom i z calej sily odgruzowujesz zapadnie.';
                    add: 'Po chwili ciezkiej pracy przejscie na dol jest wolne!';
                    yourself
        ].

        "Kuchnia: bomba dymna gdy straze nadchodza"
        (item = #smokeBomb and: [currentRoom = #kitchen
            and: [self hasFlag: #guardsApproaching]]) ifTrue: [
                self removeFlag: #guardsApproaching.
                self removeItem: #smokeBomb.
                ^OrderedCollection new
                    add: 'Rzucasz bombe dymna pod nogi wchodzacym straznikom!';
                    add: 'Gesty dym wypelnia kuchnie. Straze kasla i nie widza nic.';
                    add: 'Masz chwile na ucieczke!';
                    add: '';
                    add: 'Dokad uciekasz?';
                    add: '  idz kwatery_sluzby';
                    add: '  idz sala_biesiadna';
                    yourself
        ].

        "Kwatery strazy: bomba dymna - ratunek"
        (item = #smokeBomb and: [currentRoom = #guardQuarters]) ifTrue: [
            self removeItem: #smokeBomb.
            self addFlag: #guardsAlerted.
            currentRoom := #kitchen.
            ^OrderedCollection new
                add: 'Rzucasz bombe dymna prosto w zblizajacych sie straznikow!';
                add: 'Gesty dym wypelnia pomieszczenie. W zamieszaniu masz szanse uciec!';
                add: '';
                add: 'Wycofujesz sie do kuchni.';
                yourself
        ].

        "Biuro szambelana: rozne sposoby neutralizacji"
        (item = #dagger and: [currentRoom = #stewardOffice
            and: [(self hasFlag: #stewardNeutralized) not]]) ifTrue: [
                self addFlag: #stewardNeutralized.
                self removeFlag: #stewardAwoken.
                ^OrderedCollection new
                    add: 'Wyciagasz sztylet i cichym, precyzyjnym ruchem pozbywasz sie szambelana.';
                    add: 'To brudna robota, ale konieczna. Juz nie stanowi zagrozenia.';
                    yourself
        ].
        (item = #sharpDagger and: [currentRoom = #stewardOffice
            and: [(self hasFlag: #stewardNeutralized) not]]) ifTrue: [
                self addFlag: #stewardNeutralized.
                self removeFlag: #stewardAwoken.
                ^OrderedCollection new
                    add: 'Wyciagasz naostrzony sztylet i cichym, precyzyjnym ruchem pozbywasz';
                    add: 'sie szambelana. Ostrze wchodzi jak w maslo. Juz nie stanowi zagrozenia.';
                    yourself
        ].
        (item = #smokeBomb and: [currentRoom = #stewardOffice
            and: [(self hasFlag: #stewardNeutralized) not]]) ifTrue: [
                self addFlag: #stewardNeutralized.
                self removeFlag: #stewardAwoken.
                self removeItem: #smokeBomb.
                ^OrderedCollection new
                    add: 'Rzucasz bombe dymna. Gesty dym wypelnia pomieszczenie.';
                    add: 'Szambelan kasle, potyka sie i traci przytomnosc. Juz ci nie zagrozi.';
                    yourself
        ].
        (item = #rope and: [currentRoom = #stewardOffice
            and: [(self hasFlag: #stewardNeutralized) not]]) ifTrue: [
                self addFlag: #stewardNeutralized.
                self removeFlag: #stewardAwoken.
                self removeItem: #rope.
                ^OrderedCollection new
                    add: 'Podchodzisz cicho do lunatykujacego szambelana i sprawnie wiazesz go lina.';
                    add: 'Knebluesz mu usta szmatka ze stolika. Juz ci nie zagrozi.';
                    yourself
        ].

        "Warsztat: swieczka znajduje medalik slonca"
        (item = #candle and: [currentRoom = #workshop
            and: [(self has: #sunMedallion) not]]) ifTrue: [
                self addItem: #sunMedallion.
                ^OrderedCollection new
                    add: 'Zapalasz swieczke i rozgladasz sie uwaznie. Nagle dostrzegasz';
                    add: 'blysk w posadzce. Pochylasz sie - jest to drobny medalik';
                    add: 'przedstawiajacy wizerunek slonca. Zabierasz go.';
                    yourself
        ].

        "Kwatery rodziny: kosci/zabawka uspokajaja psy, inne powoduja przegrana"
        (item = #gnawedBones and: [currentRoom = #familyQuarters
            and: [(self hasFlag: #dogsCalmed) not]]) ifTrue: [
                self addFlag: #dogsCalmed.
                self removeItem: #gnawedBones.
                ^OrderedCollection new
                    add: 'Szybkim ruchem wyjmujesz kosci spod pazuchy i rzucasz je na podloge.';
                    add: 'Rozwscieczone psy natychmiast traca toba zainteresowanie,';
                    add: 'ze smakiem rzucajac sie na kosci.';
                    yourself
        ].
        (item = #dogToy and: [currentRoom = #familyQuarters
            and: [(self hasFlag: #dogsCalmed) not]]) ifTrue: [
                self addFlag: #dogsCalmed.
                self removeItem: #dogToy.
                ^OrderedCollection new
                    add: 'Aport! Rzucasz pluszowego bobra w kat pokoju. Psy, uradowane,';
                    add: 'pedza za zabawka. Jeden z nich chwyta pluszaka, a pozostale';
                    add: 'z werwa probuja mu go wyrwac. Warczenie ustaje, a znad loza';
                    add: 'wystaja jedynie wesolo merdajace ogony. Psy kompletnie zapominaja';
                    add: 'o twoim istnieniu.';
                    yourself
        ].
        "Inny przedmiot uzyty na wsciekklych psach - smierc"
        (currentRoom = #familyQuarters and: [(self hasFlag: #dogsCalmed) not]) ifTrue: [
            self gameOver.
            result := OrderedCollection new.
            result add: ''.
            result add: World horizontalLine.
            result add: 'Kosztowny blad...'.
            result add: ''.
            result add: 'Rozwscieczone psy rzucaja sie na ciebie. Kly pierwszego psa zatapiaja'.
            result add: 'sie w twojej lewej lydce, a ty slyszysz tylko chrzpot wlasnych'.
            result add: 'pekajacych sciegien. Czujesz nagly, przeszywajacy bol, ktory zwala'.
            result add: 'cie z nog. Z jekiem upadasz na kolana, widzac jak drugi pies juz'.
            result add: 'dociera do ciebie. Z glosnym charknieciem chwyta cie za gardlo.'.
            result add: 'Czujesz cuchnacy oddech, a lepka struga psiej sliny splywa na twoj'.
            result add: 'policzek. Probujesz krzyknac, ale z twojego gardla nie wydobywa sie'.
            result add: 'zaden dzwiek. Krew tryska na drogi jedwabny dywan.'.
            result add: 'Nie czujesz juz nawet bolu.'.
            result add: ''.
            result add: 'Ostatnie, co widzisz przed zapadnieciem calkowitej ciemnosci, to maly,'.
            result add: 'spiacy chlopiec, ktory powoli otwiera oczy, patrzy sie na ciebie'.
            result add: 'wielkimi zrenicami, i cieniutkim glosem krzyczy "Fafik!"...'.
            result add: World horizontalLine.
            result add: 'Zostales rozszarpany zywcem przez psy ksiecia.'.
            ^result
        ].

        "Sypialnia ksiecia: whiskey usypia ksiecia"
        (item = #whiskeyBottle and: [currentRoom = #dukeBedroom
            and: [(self hasFlag: #dukeAsleep) not]]) ifTrue: [
                self addFlag: #dukeAsleep.
                self removeItem: #whiskeyBottle.
                ^OrderedCollection new
                    add: 'Skradasz sie cicho do stolika nocnego i dolewasz whiskey do dzbanka';
                    add: 'z napojem ksiecia. Ksiaze jest tak pochloniety treningiem, ze nic';
                    add: 'nie zauwaza. Gdy wroci do picia, twarda whiskey szybko go uspi.';
                    yourself
        ].

        "Biuro ksiecia: cygaro odblokowuje popielniczke z kluczami"
        (item = #cigar and: [currentRoom = #dukeOffice]) ifTrue: [
            self addItem: #ironKey.
            self removeItem: #cigar.
            ^OrderedCollection new
                add: 'Odkladasz cygaro do misternej popielniczki. Nagle zdajesz sobie sprawe,';
                add: 'ze posiada ona drugie dno! Gdy zdejmujesz gorna czesc, twoim oczom';
                add: 'ukazuja sie ciezkie zeliwne klucze...';
                add: 'Zabierasz je natychmiast!';
                yourself
        ].

        "Salon: zloty klucz otwiera drzwi do biura ksiecia"
        (item = #goldenKey and: [currentRoom = #salon
            and: [(self hasFlag: #officeDoorOpen) not]]) ifTrue: [
                self addFlag: #officeDoorOpen.
                ^OrderedCollection new
                    add: 'Przekrecasz klucz w zamku drzwi prowadzacych do biura ksiecia.';
                    add: 'Slychac cichy trzask - drzwi sa teraz otwarte!';
                    yourself
        ].

        "Dziedziniec: rzut moneta do fontanny, zeliwny klucz do bramy"
        (item = #smallCoin and: [currentRoom = #courtyard]) ifTrue: [
            self removeItem: #smallCoin.
            ^OrderedCollection new
                add: 'Wrzucasz monete do fontanny. Moneta z cichym pluskiem znika w wodzie.';
                add: 'Moze przyniesie szczescie?';
                yourself
        ].
        (item = #ironKey and: [currentRoom = #courtyard
            and: [(self hasFlag: #gateOpen) not]]) ifTrue: [
                self addFlag: #gateOpen.
                ^OrderedCollection new
                    add: 'Wkladasz klucze do zamka bramy i przekrecasz. Z metalicznym zgrzytem';
                    add: 'brama uchyla sie. Droga ucieczki jest otwarta!';
                    yourself
        ].

        "Astrolabium: lina do okna"
        (item = #rope and: [currentRoom = #astrolabe
            and: [(self hasFlag: #ropeAttached) not]]) ifTrue: [
                self addFlag: #ropeAttached.
                self removeItem: #rope.
                ^OrderedCollection new
                    add: 'Mocujesz line przy oknie. Teraz mozesz bezpiecznie zjechac na dol';
                    add: 'i wydostac sie z zamku!';
                    yourself
        ].

        "Domyslne uzycie - brak efektu"
        ^OrderedCollection new
            add: 'Uzycie ''', (World itemDisplayName: item),
                 ''' nie daje zadnego efektu w tym miejscu.';
            yourself
    ]

    "Akcje specjalne - komendy dedykowane pokojom"

    handleSpecialAction: key [
        | result |
        result := OrderedCollection new.
        gameActive ifFalse: [
            result add: 'Gra sie zakonczyla.'. ^result
        ].
        ^self applySpecialAction: key
    ]

    applySpecialAction: key [
        | tMsg result |

        "Szczyt wiezy: wyjdz oknem"
        key = 'wyjdz_oknem' ifTrue: [
            currentRoom = #topOfTower ifFalse: [
                ^OrderedCollection new
                    add: 'Nie jestes na szczycie wiezy.'; yourself
            ].
            (self has: #crystalBall) ifTrue: [^self winningWindow].
            ^OrderedCollection new
                add: 'Mozesz wyjsc oknem, ale nie masz jeszcze krysztalowej kuli!';
                add: 'Nie mozesz wrocic z pustymi rekami.';
                yourself
        ].

        "Kuchnia: ukrywanie sie przed straznikami"
        key = 'ukryj_w_kotle' ifTrue: [
            (currentRoom = #kitchen and: [self hasFlag: #guardsApproaching]) ifFalse: [
                ^OrderedCollection new
                    add: 'Nie ma powodu, zeby chowac sie w kotle.'; yourself
            ].
            self removeFlag: #guardsApproaching.
            ^OrderedCollection new
                add: 'Wskakujesz do wielkiego kotla i zamykasz pokrywe!';
                add: 'Straze wchodza do kuchni, rozgladaja sie, burca cos pod nosem';
                add: 'i po chwili wychodza. Udalo sie!';
                add: '';
                add: 'Wychodzisz z kotla. Mozesz teraz bezpiecznie przejsc dalej.';
                yourself
        ].
        key = 'ukryj_pod_stolem' ifTrue: [
            (currentRoom = #kitchen and: [self hasFlag: #guardsApproaching]) ifFalse: [
                ^OrderedCollection new
                    add: 'Nie ma powodu, zeby chowac sie pod stolem.'; yourself
            ].
            self gameOver.
            ^OrderedCollection new
                add: '';
                add: World horizontalLine;
                add: 'Chowasz sie pod stolem, ale niestety twoja noga wystaje.';
                add: 'Jeden ze straznikow zauwaza cie natychmiast.';
                add: '"A kogo my tu mamy?!" - krzyczy straznik, wyciagajac cie za noge.';
                add: 'Zostajesz pojmany przez straze zamkowa.';
                add: World horizontalLine;
                yourself
        ].
        key = 'ukryj_w_piecu' ifTrue: [
            (currentRoom = #kitchen and: [self hasFlag: #guardsApproaching]) ifFalse: [
                ^OrderedCollection new
                    add: 'Nie ma powodu, zeby chowac sie w piecu.'; yourself
            ].
            self removeFlag: #guardsApproaching.
            ^OrderedCollection new
                add: 'Wciskasz sie do wychlodzonego pieca! Na szczescie nie pali sie w nim ogien.';
                add: 'Straze wchodza, rozgladaja sie i po chwili wychodza mruczac o szczurach.';
                add: 'Udalo sie!';
                add: '';
                add: 'Wychodzisz z pieca caly w sadzy. Mozesz przejsc dalej.';
                yourself
        ].

        "Kwatery sluzby: zaloz stroj pokojowki"
        key = 'ubierz_stroj' ifTrue: [
            currentRoom = #servantQuarters ifFalse: [
                ^OrderedCollection new add: 'Nie mozesz tego tutaj zrobic.'; yourself
            ].
            (self hasFlag: #maidOutfitWorn) ifTrue: [
                ^OrderedCollection new add: 'Juz masz na sobie stroj pokojowki.'; yourself
            ].
            tMsg := self decrementTime: 2.
            gameActive ifFalse: [^tMsg].
            self addFlag: #maidOutfitWorn.
            result := OrderedCollection new.
            tMsg do: [:l | result add: l].
            result add: 'Zakladasz stroj pokojowki znaleziony w szafie. Czujesz sie...'.
            result add: 'dziwnie. Ale przynajmniej mozesz udawac, ze tu pracujesz,'.
            result add: 'gdyby ktos cie zobaczyl.'.
            ^result
        ].

        "Warsztat: plecenie liny i ostrzenie sztyletu"
        key = 'plec_line' ifTrue: [
            currentRoom = #workshop ifFalse: [
                ^OrderedCollection new add: 'Nie mozesz tego tutaj zrobic.'; yourself
            ].
            (self has: #rope) ifTrue: [
                ^OrderedCollection new add: 'Masz juz line.'; yourself
            ].
            tMsg := self decrementTime: 4.
            gameActive ifFalse: [^tMsg].
            self addItem: #rope.
            result := OrderedCollection new.
            tMsg do: [:l | result add: l].
            result add: 'Siadasz przy krosnach i konczysz plecenie jednej z lin.'.
            result add: 'Po chwili ciezkiej pracy trzymasz w rekach solidna line!'.
            ^result
        ].
        key = 'naostrz_sztylet' ifTrue: [
            currentRoom = #workshop ifFalse: [
                ^OrderedCollection new add: 'Nie mozesz tego tutaj zrobic.'; yourself
            ].
            (self hasFlag: #daggerSharpened) ifTrue: [
                ^OrderedCollection new add: 'Sztylet jest juz naostrzony.'; yourself
            ].
            (self has: #dagger) ifFalse: [
                ^OrderedCollection new add: 'Nie mozesz tego tutaj zrobic.'; yourself
            ].
            tMsg := self decrementTime: 3.
            gameActive ifFalse: [^tMsg].
            self addFlag: #daggerSharpened.
            self removeItem: #dagger.
            self addItem: #sharpDagger.
            result := OrderedCollection new.
            tMsg do: [:l | result add: l].
            result add: 'Bierzesz sztylet i ostrzysz go na kamieniu szlifierskim.'.
            result add: 'Po chwili ostrze jest ostre jak brzytwa.'.
            ^result
        ].

        "Sala biesiadna: jedzenie i tron"
        key = 'skosztuj_jedzenie' ifTrue: [
            currentRoom = #diningHall ifFalse: [
                ^OrderedCollection new add: 'Nie mozesz tego tutaj zrobic.'; yourself
            ].
            tMsg := self decrementTime: 3.
            gameActive ifFalse: [^tMsg].
            result := OrderedCollection new.
            tMsg do: [:l | result add: l].
            result add: 'Kosztujesz resztek ze szlacheckiego stolu. Pyszne! Wyszukane'.
            result add: 'dania, jakich nie jadasz na co dzien. Pieczony bazant, tarta'.
            result add: 'z owocami morza, wino... Smakuje pysznie.'.
            ^result
        ].
        key = 'usiadz_na_tronie' ifTrue: [
            currentRoom = #diningHall ifFalse: [
                ^OrderedCollection new add: 'Nie mozesz tego tutaj zrobic.'; yourself
            ].
            tMsg := self decrementTime: 2.
            gameActive ifFalse: [^tMsg].
            result := OrderedCollection new.
            tMsg do: [:l | result add: l].
            result add: 'Siadasz na tronie. Czujesz poczucie dumy - przez chwile jestes'.
            result add: 'ksieciem! Rozgladajac sie z tronu, dostrzegasz pieknie mieniacce'.
            result add: 'sie w swietle swiec zlocone slonce wyrzezbione na suficie.'.
            result add: 'Kolejne slonce w tym zamku...'.
            ^result
        ].

        "Dziedziniec: lawka, brama, spacer"
        key = 'usiadz_na_lawce' ifTrue: [
            currentRoom = #courtyard ifFalse: [
                ^OrderedCollection new add: 'Nie mozesz tego tutaj zrobic.'; yourself
            ].
            tMsg := self decrementTime: 2.
            gameActive ifFalse: [^tMsg].
            result := OrderedCollection new.
            tMsg do: [:l | result add: l].
            result add: 'Siadasz na lawce i rozgladasz sie dookola. Ogrod jest przepiekny.'.
            result add: 'Na samym jego srodku stoi fontanna, ktorej szczyt zdobi maly kanarek.'.
            result add: 'Zdajesz sobie sprawe, ze bardzo lubisz kanarki.'.
            ^result
        ].
        key = 'zobacz_brame' ifTrue: [
            currentRoom = #courtyard ifFalse: [
                ^OrderedCollection new add: 'Nie mozesz tego tutaj zrobic.'; yourself
            ].
            tMsg := self decrementTime: 2.
            gameActive ifFalse: [^tMsg].
            result := OrderedCollection new.
            tMsg do: [:l | result add: l].
            result add: 'Wejscia strzeze potezna brama zamknieta na klucz. Wysokie zlote prety'.
            result add: 'chronia dostepu do czesci, w ktorej ty juz i tak jestes. Na wysokosci'.
            result add: 'twoich oczu widzisz zdobienia, ktore przedstawiaja herb ksiecia,'.
            result add: 'to jest zlote slonce.'.
            (self hasFlag: #gateOpen)
                ifTrue:  [result add: 'Brama jest obecnie otwarta.']
                ifFalse: [result add: 'Brama jest zamknieta na klucz.'].
            ^result
        ].
        key = 'spacer_po_ogrodach' ifTrue: [
            currentRoom = #courtyard ifFalse: [
                ^OrderedCollection new add: 'Nie mozesz tego tutaj zrobic.'; yourself
            ].
            tMsg := self decrementTime: 3.
            gameActive ifFalse: [^tMsg].
            result := OrderedCollection new.
            tMsg do: [:l | result add: l].
            (self has: #dogToy) ifFalse: [
                self addItem: #dogToy.
                result add: 'Przechadzasz sie po ogrodach, gdy nagle twoja uwage przykuwa'.
                result add: 'zabawka dla psow lezaca gdzies w krzakach. Jest to pluszowy bobr,'.
                result add: 'ktory ewidentnie byl wielokrotnie uzywany przez psy lub inne'.
                result add: 'zwierzeta. Zabierasz go - moze sie przyda.'.
                ^result
            ].
            result add: 'Przechadzasz sie po ogrodach. Jest pieknie, ale nie znajdujesz'.
            result add: 'juz nic ciekawego.'.
            ^result
        ].

        "Sala balowa: rozmowa z ksiezniczka"
        key = 'porozmawiaj' ifTrue: [
            currentRoom = #ballroom ifFalse: [
                ^OrderedCollection new add: 'Nie ma tu nikogo, z kim moglbys porozmawiac.'; yourself
            ].
            tMsg := self decrementTime: 5.
            gameActive ifFalse: [^tMsg].
            result := OrderedCollection new.
            tMsg do: [:l | result add: l].
            (Dialog startConversation: self) do: [:l | result add: l].
            ^result
        ].

        "Salon: interakcja z ksiazkami"
        key = 'wysun_czerwona' ifTrue: [
            currentRoom = #salon ifFalse: [
                ^OrderedCollection new add: 'Nie mozesz tego tutaj zrobic.'; yourself
            ].
            tMsg := self decrementTime: 1.
            gameActive ifFalse: [^tMsg].
            result := OrderedCollection new.
            tMsg do: [:l | result add: l].
            result add: 'Wysuwasz czerwona ksiazke... Za nia znajduje sie jedynie tyl szafy.'.
            result add: 'Nic ciekawego.'.
            ^result
        ].
        key = 'wysun_niebieska' ifTrue: [
            currentRoom = #salon ifFalse: [
                ^OrderedCollection new add: 'Nie mozesz tego tutaj zrobic.'; yourself
            ].
            tMsg := self decrementTime: 1.
            gameActive ifFalse: [^tMsg].
            result := OrderedCollection new.
            tMsg do: [:l | result add: l].
            (self has: #whiskeyBottle) ifTrue: [
                result add: 'Za niebieska ksiazka jest puste miejsce - juz zabrales whiskey.'.
                ^result
            ].
            self addItem: #whiskeyBottle.
            result add: 'Wysuwasz niebieska ksiazke... Za nia schowana jest butelka dosc'.
            result add: 'drogiego trunku - whiskey! Co prawda jest ona jedynie do polowy'.
            result add: 'pelna, ale zabierasz ja.'.
            ^result
        ].

        "Biuro ksiecia: czytanie ksiazki"
        key = 'czytaj_ksiazke' ifTrue: [
            currentRoom = #dukeOffice ifFalse: [
                ^OrderedCollection new add: 'Nie mozesz tego tutaj zrobic.'; yourself
            ].
            tMsg := self decrementTime: 20.
            result := OrderedCollection new.
            result add: 'Jedna z ksiazek na biurku ksiecia nosi tytul "Learn You a Haskell for Great Good!"'.
            result add: 'Zanurzasz sie w lekturze. Jest to doprawdy interesujaca ksiazka.'.
            result add: 'Jej lektura tak cie wciagnela, ze spedziles nad nia naprawde'.
            result add: 'DUZO czasu...'.
            tMsg do: [:l | result add: l].
            ^result
        ].

        "Sypilania ksiecia: pojedynek, tajne przejscie"
        key = 'zmierz_sie' ifTrue: [
            currentRoom = #dukeBedroom ifFalse: [
                ^OrderedCollection new add: 'Nie mozesz tego tutaj zrobic.'; yourself
            ].
            (self hasFlag: #dukeAsleep) ifTrue: [
                ^OrderedCollection new add: 'Ksiaze spi twardo. Nie ma z kim walczyc.'; yourself
            ].
            self gameOver.
            ^OrderedCollection new
                add: '';
                add: World horizontalLine;
                add: 'Wychodzisz z cienia i stajesz naprzeciw ksiecia.';
                add: '"A wiec mamy intruza!" - ryczy ksiaze, unoszac miecz.';
                add: 'Zanim zdazysz mrugnac, ksiaze wykonuje perfekcyjne ciecie.';
                add: 'Ostatnie co widzisz, to blask stali i podloge zblizajaca sie';
                add: 'do twoich oczu...';
                add: World horizontalLine;
                add: 'Ksiaze bez problemu dekapituje bohatera. Koniec gry.';
                yourself
        ].
        key = 'uzyj_przejscia' ifTrue: [
            currentRoom = #dukeBedroom ifFalse: [
                ^OrderedCollection new
                    add: 'Nie ma tu zadnego tajnego przejscia. A przynajmniej jeszcze go nie znalazles.';
                    yourself
            ].
            (self hasFlag: #secretPassageFound) ifFalse: [
                ^OrderedCollection new
                    add: 'Nie ma tu zadnego tajnego przejscia. A przynajmniej jeszcze go nie znalazles.';
                    yourself
            ].
            (self has: #crystalBall) ifTrue: [^self winningSecretPassage].
            ^OrderedCollection new
                add: 'Zagladasz w ciemny otwor przejscia... i cofasz sie.';
                add: 'Nie po to ryzykowales glowe, zeby uciec z pustymi rekami.';
                add: 'Najpierw znajdz krysztalowa kule. Zlecenia sie nie porzuca.';
                yourself
        ].

        "Kwatery rodziny: kolysanka"
        key = 'kolysanka' ifTrue: [
            ((currentRoom = #familyQuarters)
                and: [(self hasFlag: #dogsCalmed)
                and: [self roomSearched: #familyQuarters]]) ifFalse: [
                    ^OrderedCollection new add: 'Nie mozesz tego tutaj zrobic.'; yourself
            ].
            tMsg := self decrementTime: 3.
            gameActive ifFalse: [^tMsg].
            result := OrderedCollection new.
            tMsg do: [:l | result add: l].
            result add: 'Spiewasz cicha kolysanke spiacym dzieciom ksiecia.'.
            result add: 'Wydaje sie, ze usmiechaja sie przez sen. Milutkie.'.
            result add: 'Niestety straciles troche czasu.'.
            ^result
        ].

        "Astrolabium: badanie planet, specjalna interakcja ze sloncem i ksiezycem"
        ((#('zbadaj_merkurego' 'zbadaj_wenus' 'zbadaj_ziemie' 'zbadaj_marsa'
            'zbadaj_jowisza' 'zbadaj_saturna' 'zbadaj_urana' 'zbadaj_neptuna')
                includes: key)
            and: [currentRoom = #astrolabe]) ifTrue: [
                tMsg := self decrementTime: 2.
                gameActive ifFalse: [^tMsg].
                result := OrderedCollection new.
                tMsg do: [:l | result add: l].
                result add: 'Po dokladnej analizie dochodzisz do wniosku, ze jest to jedynie'.
                result add: 'duza metalowa kula.'.
                ^result
        ].
        key = 'zbadaj_ksiezyc' ifTrue: [
            currentRoom = #astrolabe ifFalse: [
                ^OrderedCollection new add: 'Nie mozesz tego tutaj zrobic.'; yourself
            ].
            self gameOver.
            ^OrderedCollection new
                add: '';
                add: World horizontalLine;
                add: 'Podczas inspekcji ksiezyc urywa sie ze statywu i spadajac powoduje';
                add: 'pekniecie w podlodze. Obserwujesz jedynie jak poczatkowa szczelina';
                add: 'rozrasta sie na caly pokoj. Nastepnie podloga zalamuje sie i spadasz';
                add: 'w dol. Upadek jest dla ciebie zabojczy.';
                add: World horizontalLine;
                add: 'Zginales po upadku z astrolabium.';
                yourself
        ].
        key = 'zbadaj_slonce' ifTrue: [
            currentRoom = #astrolabe ifFalse: [
                ^OrderedCollection new add: 'Nie mozesz tego tutaj zrobic.'; yourself
            ].
            (self hasFlag: #crystalBallTaken) ifTrue: [
                tMsg := self decrementTime: 2.
                gameActive ifFalse: [^tMsg].
                result := OrderedCollection new.
                tMsg do: [:l | result add: l].
                result add: 'Schowek w sloncu jest juz pusty - zabrales krysztalowa kule.'.
                ^result
            ].
            tMsg := self decrementTime: 2.
            gameActive ifFalse: [^tMsg].
            self addFlag: #crystalBallTaken.
            self addItem: #crystalBall.
            result := OrderedCollection new.
            tMsg do: [:l | result add: l].
            result add: 'Obmacujesz slonce i zdajesz sobie sprawe, ze nie jest ono idealnie'.
            result add: 'gladka kula, lecz posiada na sobie dwa przyciski. Kiedy je klikasz,'.
            result add: 'otwiera sie schowek, w ktorym znajduje sie ona - krysztalowa kula!'.
            result add: ''.
            result add: '*** ZNALAZLES KRYSZTALOWA KULE! ***'.
            result add: ''.
            result add: 'Blyszczaca sfera mniej wiecej wielkosci zacisniecej piesci mieni sie'.
            result add: 'w swietle ksiezyca tysiacem barw. Znalazles wreszcie obiekt swoich'.
            result add: 'poszukiwan. Teraz jedyne co pozostalo to wydostanie sie z zamku!'.
            ^result
        ].

        "Domyslnie - nieznana akcja"
        ^OrderedCollection new
            add: 'Nieznana akcja: ''', key,
                 '''. Wpisz ''instrukcje'' lub ''rozejrzyj'' aby zobaczyc dostepne polecenia.';
            yourself
    ]

    "Zakonczenia (wygrana)"

    "Wygrana przez wyjscie oknem na szczycie wiezy"
    winningWindow [
        | result |
        self gameOver.
        result := OrderedCollection new.
        result add: ''.
        result add: World horizontalLine.
        result add: '*****************************************************'.
        result add: '*                   WYGRANA!                        *'.
        result add: '*****************************************************'.
        result add: World horizontalLine.
        result add: ''.
        result add: 'Wychodzisz przez okno, tym samym ktorym wszedles. Z krysztalowa'.
        result add: 'kula bezpiecznie schowana pod plaszczem, zeskakujesz na dach'.
        result add: 'sasiedniej budowli i wymykasz sie w ciemnosc nocy.'.
        result add: ''.
        result add: 'Reginald znika w mroku uliczek Averheim, a krysztalowa kula'.
        result add: 'mieni sie delikatnie w swietle ostatnich gwiazd.'.
        result add: 'Zlecenie wykonane. Czeka cie sowita nagroda.'.
        result add: ''.
        result add: 'Pozostaly czas: ', timeLeft printString, ' minut.'.
        result add: ''.
        result add: 'Gratulacje! Ukonczyles gre "Krysztalowa Kula"!'.
        result add: World horizontalLine.
        ^result
    ]

    "Wygrana przez tajne przejscie w sypialni ksiecia"
    winningSecretPassage [
        | result |
        self gameOver.
        result := OrderedCollection new.
        result add: ''.
        result add: World horizontalLine.
        result add: '*****************************************************'.
        result add: '*                   WYGRANA!                        *'.
        result add: '*****************************************************'.
        result add: World horizontalLine.
        result add: ''.
        result add: 'Wsuwasz sie w ciemny otwor tajnego przejscia. Waski korytarz'.
        result add: 'wiedzie kreta droga przez grubosc murow, az w koncu uderza cie'.
        result add: 'w twarz zimne nocne powietrze. Wychodzisz za murem zamku,'.
        result add: 'wprost w cien przybramnych zarosli.'.
        result add: ''.
        result add: 'Reginald prostuje sie, poprawia plaszcz i bez pospiechu odchodzi'.
        result add: 'w mrok Averheim. Krysztalowa kula mieni sie delikatnie pod tkanina.'.
        result add: 'Nikt go nie widzial. Nikt nigdy sie nie dowie.'.
        result add: 'Zlecenie wykonane. Czeka cie sowita nagroda.'.
        result add: ''.
        result add: 'Pozostaly czas: ', timeLeft printString, ' minut.'.
        result add: ''.
        result add: 'Gratulacje! Ukonczyles gre "Krysztalowa Kula"!'.
        result add: World horizontalLine.
        ^result
    ]
]


"Klasa Game - glowna klasa gry"

Object subclass: Game [
    | state |

    Game class >> new [
        | g |
        g := super new.
        g init.
        ^g
    ]

    init [
        state := GameState new.
    ]

    "Pomocnicze - drukuje kazda linie z kolekcji w osobnej linii"
    printLines: aCollection [
        aCollection do: [:line |
            Transcript showCr: line
        ]
    ]

    "Baner powitalny wyswietlany raz na samym poczatku"
    welcomeBanner [
        | result |
        result := OrderedCollection new.
        result add: World horizontalLine.
        result add: '  KRYSZTALOWA KULA'.
        result add: '  PARP 26L. Maciej Boguslawski, Hubert Kaczynski, Bartosz Zelazko'.
        result add: '  (wersja Smalltalk)'.
        result add: World horizontalLine.
        ^result
    ]

    "Wprowadzenie fabularne"
    introduction [
        | result |
        result := OrderedCollection new.
        result add: ''.
        result add: World horizontalLine.
        result add: '   K R Y S Z T A L O W A   K U L A'.
        result add: '   ==============================='.
        result add: World horizontalLine.
        result add: ''.
        result add: 'Nazywasz sie Reginald, jestes profesjonalnym wlamywaczem i zlodziejem.'.
        result add: 'Akurat tej ciemnej nocy znajdujesz sie w sercu miasta Averheim.'.
        result add: 'Tutaj wlasnie miesci sie siedziba ksiecia elektora Mariusza Leitdorfa,'.
        result add: 'z ktorym zwiazane jest twoje najnowsze zlecenie.'.
        result add: ''.
        result add: 'Masz za zadanie znalezc drogocenny przedmiot, a nastepnie wyniesc go'.
        result add: 'z zamku ksiecia niezauwazony. Rozchodzi sie o krysztalowa kule -'.
        result add: 'blyszczaca sfere mniej wiecej wielkosci zacisnietej piesci.'.
        result add: 'Ksiaze trzyma ja blisko siebie w czesci zamku zarezerwowanej'.
        result add: 'dla jego prywatnych kwater.'.
        result add: ''.
        result add: 'Wlamujesz sie w srodku nocy, kiedy wiekszosc sluzby i mieszkancow'.
        result add: 'powinna spac. Niedlugo jednak zapieje pierwszy kogut i misja'.
        result add: 'skonczy sie niepowodzeniem. Spiesz sie, a czeka cie sowita nagroda.'.
        result add: ''.
        result add: 'Powodzenia...'.
        result add: ''.
        result add: World horizontalLine.
        result add: 'Twoj ekwipunek:'.
        result add: '  - Lom'.
        result add: '  - Sztylet'.
        result add: '  - Bomba dymna (jednorazowa)'.
        result add: '  - Swieczka'.
        result add: World horizontalLine.
        ^result
    ]

    "Tekstowe instrukcje obslugi gry"
    instructions [
        | result |
        result := OrderedCollection new.
        result add: ''.
        result add: World horizontalLine.
        result add: 'INSTRUKCJE GRY - KRYSZTALOWA KULA'.
        result add: World horizontalLine.
        result add: ''.
        result add: 'PODSTAWOWE KOMENDY:'.
        result add: '  rozejrzyj           - Rozejrzyj sie w pomieszczeniu'.
        result add: '  przeszukaj          - Przeszukaj pomieszczenie'.
        result add: '  ekwipunek           - Pokaz zawartosc ekwipunku'.
        result add: '  czas                - Sprawdz pozostaly czas'.
        result add: '  instrukcje          - Wyswietl te instrukcje'.
        result add: '  restart             - Rozpocznij gre od nowa'.
        result add: '  quit                - Zakoncz program'.
        result add: ''.
        result add: 'PORUSZANIE SIE:'.
        result add: '  idz <pokoj>         - Przejdz do sasiedniego pokoju (np. ''idz kuchnia'')'.
        result add: '                        Mozesz tez wpisac sama nazwe pokoju (np. ''kuchnia'')'.
        result add: ''.
        result add: 'PRZEDMIOTY:'.
        result add: '  uzyj <przedmiot>    - Uzyj przedmiotu z ekwipunku (0 min)'.
        result add: '                        np. ''uzyj sztylet'''.
        result add: ''.
        result add: 'AKCJE DODATKOWE:'.
        result add: '  Rozne akcje dostepne w poszczegolnych pokojach.'.
        result add: '  Uzyj ''rozejrzyj'' aby zobaczyc dostepne opcje.'.
        result add: ''.
        result add: 'DIALOG:'.
        result add: '  odpowiedz <numer>   - Odpowiedz w aktywnym dialogu'.
        result add: '                        (lub po prostu wpisz numer, np. ''2'')'.
        result add: ''.
        result add: 'UWAGA: Kazde przejscie i przeszukanie kosztuje czas!'.
        result add: 'Przedmioty uzywane sa za darmo czasowo. Masz okolo 2 godzin.'.
        result add: World horizontalLine.
        ^result
    ]

    "Wczytuje linie polecenia ze standardowego wejscia"
    "Zwraca nil w przypadku konca strumienia"
    readCommand [
        | stream |
        stream := FileStream stdin.
        stream atEnd ifTrue: [^nil].
        ^stream nextLine
    ]

    "Glowna metoda uruchamiajaca gre"
    run [
        self printLines: self welcomeBanner.
        self printLines: self introduction.
        self printLines: self instructions.
        "Wyswietl opis poczatkowego pokoju"
        self printLines: state handleLook.
        self loop
    ]

    "Wewnetrzna petla obslugujaca kolejne polecenia"
    loop [
        [true] whileTrue: [
            state wantsQuit ifTrue: [
                Transcript showCr: 'Do widzenia!'.
                ^self
            ].
            state wantsRestart ifTrue: [
                Transcript showCr: ''.
                Transcript showCr: 'Restart gry...'.
                Transcript showCr: ''.
                state := GameState new.
                self printLines: self introduction.
                self printLines: self instructions.
                self printLines: state handleLook.
            ] ifFalse: [
                state gameActive ifFalse: [
                    Transcript showCr: ''.
                    Transcript showCr: World horizontalLine.
                    Transcript showCr: '  Gra zakonczyla sie.'.
                    Transcript showCr: '  Wpisz ''restart'' aby zagrac ponownie.'.
                    Transcript showCr: '  Wpisz ''quit'' aby zakonczyc program.'.
                    Transcript showCr: World horizontalLine.
                ].
                self readPromptThen
            ]
        ]
    ]

    "Wyswietla znak zachety, czyta linie i wystosowuje polecenie"
    readPromptThen [
        | line cmd |
        Transcript show: '> '.
        Transcript flush.
        line := self readCommand.
        line isNil ifTrue: [
            Transcript showCr: ''.
            Transcript showCr: 'Koniec strumienia wejscia. Do widzenia!'.
            state signalQuit.
            ^self
        ].
        cmd := Parser parse: line.
        self dispatchCommand: cmd
    ]

    "Dispatcher polecen - wywoluje wlasciwy handler"
    dispatchCommand: cmd [
        | kind data |
        kind := cmd kind.
        data := cmd data.
        kind = #empty ifTrue: [^self].
        kind = #quit ifTrue: [
            state signalQuit.
            ^self
        ].
        kind = #restart ifTrue: [
            state signalRestart.
            ^self
        ].
        kind = #help ifTrue: [
            self printLines: self instructions.
            ^self
        ].
        kind = #look ifTrue: [
            self printLines: state handleLook.
            ^self
        ].
        kind = #search ifTrue: [
            self printLines: state handleSearch.
            ^self
        ].
        kind = #inventory ifTrue: [
            self printLines: state handleInventory.
            ^self
        ].
        kind = #timeCheck ifTrue: [
            self printLines: state handleTimeCheck.
            ^self
        ].
        kind = #go ifTrue: [
            self printLines: (state handleGo: data).
            ^self
        ].
        kind = #use ifTrue: [
            self printLines: (state handleUse: data).
            ^self
        ].
        kind = #action ifTrue: [
            self printLines: (state handleSpecialAction: data).
            ^self
        ].
        kind = #answer ifTrue: [
            state conversationStage isNil ifTrue: [
                Transcript showCr: 'Nie prowadzisz teraz zadnej rozmowy.'.
                ^self
            ].
            self printLines: (Dialog respondInDialog: data state: state).
            ^self
        ].
        kind = #unknown ifTrue: [
            Transcript showCr: '? ', data.
            ^self
        ].
    ]
]


"Uruchomienie gry"

Game new run.
