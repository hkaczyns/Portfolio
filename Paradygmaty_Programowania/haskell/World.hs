-- Zawiera opisy swiata gry: nazwy pokoi,
-- mozliwe polaczenia miedzy pokojami, listy mozliwych do przeszukania pokoi,
-- mapowania nazw przedmiotow
module World
  ( -- Stale gry
    movementCost
  , searchCost
  , startingTime
    -- Wyswietlanie pokoi
  , roomName
  , describeRoom
  , exitsFrom
  , canSearch
  , additionalActions
    -- Sciezki / przejscia
  , canMoveTo
    -- Przedmioty
  , itemName
  , itemDisplayName
  , itemKey
  , parseItem
    -- Pomocnicze
  , parseRoom
  , horizontalLine
  ) where

import qualified Data.Set as Set
import Data.Char (toLower)
import Types

-- Koszt czasowy przejscia miedzy pokojami
movementCost :: Int
movementCost = 3

-- Koszt czasowy przeszukania pomieszczenia
searchCost :: Int
searchCost = 4

-- Poczatkowy budzet czasowy gracza
startingTime :: Int
startingTime = 120

-- Linia do separacji sekcji
horizontalLine :: String
horizontalLine = "========================================"

-- Czytelna nazwa pokoju
roomName :: Room -> String
roomName TopOfTower      = "=== SZCZYT WIEZY ==="
roomName MiddleOfTower   = "=== SRODEK WIEZY ==="
roomName BottomOfTower   = "=== PARTER WIEZY ==="
roomName Kitchen         = "=== KUCHNIA ==="
roomName GuardQuarters   = "=== KWATERY STRAZY ==="
roomName ServantQuarters = "=== KWATERY SLUZBY ==="
roomName Workshop        = "=== WARSZTAT ==="
roomName DiningHall      = "=== SALA BIESIADNA ==="
roomName Courtyard       = "=== DZIEDZINIEC ==="
roomName Ballroom        = "=== SALA BALOWA ==="
roomName Salon           = "=== SALON ==="
roomName ThroneRoom      = "=== SALA TRONOWA ==="
roomName StewardOffice   = "=== BIURO SZAMBELANA ==="
roomName DukeOffice      = "=== BIURO KSIECIA ==="
roomName FamilyQuarters  = "=== KWATERY RODZINY KSIECEJ ==="
roomName DukeBedroom     = "=== SYPIALNIA KSIECIA ==="
roomName Astrolabe       = "=== ASTROLABIUM ==="
roomName CastleExit      = "=== WYJSCIE Z ZAMKU ==="

-- Klucz tekstowy pokoju (uzywany w komendach 'idz <key>')
roomKey :: Room -> String
roomKey TopOfTower      = "szczyt_wiezy"
roomKey MiddleOfTower   = "srodek_wiezy"
roomKey BottomOfTower   = "parter_wiezy"
roomKey Kitchen         = "kuchnia"
roomKey GuardQuarters   = "kwatery_strazy"
roomKey ServantQuarters = "kwatery_sluzby"
roomKey Workshop        = "warsztat"
roomKey DiningHall      = "sala_biesiadna"
roomKey Courtyard       = "dziedziniec"
roomKey Ballroom        = "sala_balowa"
roomKey Salon           = "salon"
roomKey ThroneRoom      = "sala_tronowa"
roomKey StewardOffice   = "biuro_szambelana"
roomKey DukeOffice      = "biuro_ksiecia"
roomKey FamilyQuarters  = "kwatery_rodziny"
roomKey DukeBedroom     = "sypialnia_ksiecia"
roomKey Astrolabe       = "astrolabium"
roomKey CastleExit      = "wyjscie_z_zamku"

-- Parsuje string na pokoj (akceptuje wersje i z podkresleniami i ze spacjami)
parseRoom :: String -> Maybe Room
parseRoom s =
  let normalized = map toLower (replaceSpaces s)
  in lookup normalized roomTable
  where
    replaceSpaces = map (\c -> if c == ' ' then '_' else c)
    roomTable = [ (roomKey r, r) | r <- [minBound..maxBound] ]

-- Czytelna polska nazwa przedmiotu (w ekwipunku i komunikatach)
itemName :: Item -> String
itemName Crowbar        = "Lom <lom>"
itemName Dagger         = "Sztylet <sztylet>"
itemName SharpDagger    = "Ostry sztylet <ostry_sztylet>"
itemName SmokeBomb      = "Bomba dymna (jednorazowa) <bomba_dymna>"
itemName Candle         = "Swieczka <swieczka>"
itemName GnawedBones    = "Nadgryzione kosci <nadgryzione_kosci>"
itemName SmallCoin      = "Mala moneta <mala_moneta>"
itemName DogToy         = "Pluszowy bobr (zabawka dla psow) <zabawka_dla_psow>"
itemName Rope           = "Lina <lina>"
itemName Cigar          = "Cygaro (w polowie wypalone) <cygaro>"
itemName WhiskeyBottle  = "Butelka whiskey (do polowy pelna) <butelka_whiskey>"
itemName GoldenKey      = "Zloty klucz <zloty_klucz>"
itemName IronKey        = "Zeliwny klucz <zeliwny_klucz>"
itemName CrystalBall    = "*** Krysztalowa kula ***"
itemName MaidOutfit     = "Stroj pokojowki (zalozony) <stroj_pokojowki>"
itemName SunMedallion   = "Medalik z wizerunkiem slonca <medalik_slonce>"

-- Czysta nazwa wyswietlana przedmiotu, bez czesci '<key>' uzywanej
-- w listingu ekwipunku (uzywane w komunikatach np "Uzycie 'Swieczka' nie daje efektu")
itemDisplayName :: Item -> String
itemDisplayName i =
  let full = itemName i
  in case break (== '<') full of
       (lhs, "") -> stripTrailing lhs   -- brak '<', np. CrystalBall
       (lhs, _)  -> stripTrailing lhs   -- przed '<' - pomin "<key>"
  where
    stripTrailing = reverse . dropWhile (== ' ') . reverse

-- Klucz tekstowy przedmiotu uzywany w komendach 'uzyj <key>'
itemKey :: Item -> String
itemKey Crowbar        = "lom"
itemKey Dagger         = "sztylet"
itemKey SharpDagger    = "ostry_sztylet"
itemKey SmokeBomb      = "bomba_dymna"
itemKey Candle         = "swieczka"
itemKey GnawedBones    = "nadgryzione_kosci"
itemKey SmallCoin      = "mala_moneta"
itemKey DogToy         = "zabawka_dla_psow"
itemKey Rope           = "lina"
itemKey Cigar          = "cygaro"
itemKey WhiskeyBottle  = "butelka_whiskey"
itemKey GoldenKey      = "zloty_klucz"
itemKey IronKey        = "zeliwny_klucz"
itemKey CrystalBall    = "krysztalowa_kula"
itemKey MaidOutfit     = "stroj_pokojowki"
itemKey SunMedallion   = "medalik_slonce"

-- Parsuje string na przedmiot (akceptuje wieloslowowe formy ze spacjami)
parseItem :: String -> Maybe Item
parseItem s =
  let normalized = map toLower (replaceSpaces s)
  in lookup normalized itemTable
  where
    replaceSpaces = map (\c -> if c == ' ' then '_' else c)
    itemTable = [ (itemKey i, i) | i <- [minBound..maxBound] ]

-- Opis pokoju zalezny od stanu gry (np swiatlo, obecnosc wrogow)
describeRoom :: GameState -> Room -> [String]
describeRoom _ TopOfTower =
  [ "Pokoj oswietlony jedynie przez swiatlo ksiezyca wdzierajace sie przez okno,"
  , "z ktorego skorzystales. Pelen zakurzonych rupieci i antykow."
  ]
describeRoom st MiddleOfTower =
  let lit       = Set.member LightedMiddleTower (flags st)
      cleared   = Set.member TrapdoorCleared    (flags st)
      found     = Set.member TrapdoorFound      (flags st)
      lightDesc = if lit
                    then [ "Ciemny pokoj, teraz rozswietlony plomieniem twojej swieczki."
                         , "Widzisz pelno nieuzywanych juz mebli. Kazdy element wyglada"
                         , "jakby byl wart fortune, a jednak marnuje sie w tej sali."
                         ]
                    else [ "Ciemny pokoj, pelny nieuzywanych juz mebli. Kazdy element wyglada"
                         , "jakby byl wart fortune, a jednak marnuje sie w tej ciemnej sali."
                         , "Jest zbyt ciemno, zeby cokolwiek dokladnie obejrzec."
                         ]
      trapDesc | cleared    = ["Na podlodze widzisz odgruzowana zapadnie prowadzaca na dol."]
               | found      = ["Na podlodze widzisz przysypana meblami zapadnie. Wymaga odgruzowania."]
               | otherwise  = []
  in lightDesc ++ trapDesc
describeRoom _ BottomOfTower =
  [ "Pokoj oswietlony jedynie przez swiatlo ksiezyca padajace przez samotna"
  , "krate w scianie. Zauwazasz drzwi prowadzace do glownej czesci zamku."
  ]
describeRoom st Kitchen =
  let alerted = Set.member GuardsAlerted (flags st)
      lines1  = [ "Pomieszczenie, w ktorym jest malo przestrzeni - wszedzie stoja blaty,"
                , "kuchenki i paleniska, a na nich przerozne przybory kuchenne i artykuly"
                , "spozywcze. Zdaje sie, ze o tej nocnej porze nikt nie pracuje w kuchni."
                ]
      guardDesc = if alerted
                    then [ "Zza drzwi kwatery strazy dobiega cisza - straznicy najwyrazniej"
                         , "sa wciaz zaalarmowani po ostatnim incydencie."
                         ]
                    else [ "Slychac natomiast, ze zza drzwi oznaczonych symbolem halabardy"
                         , "dobiegaja dzwieki hulanki - straznicy graja w karty."
                         , "Lepiej zeby cie nie uslyszeli..."
                         ]
  in lines1 ++ guardDesc
describeRoom _ GuardQuarters =
  [ "Natychmiast po wejsciu zostajesz zauwazony przez straze, ktore porzucaja"
  , "swoja gre w pokera i rzucaja sie w twoja strone!"
  , "Nie ma czasu na ucieczke, byc moze jest cos co cie uratuje..."
  ]
describeRoom _ ServantQuarters =
  [ "Zwykly pokoj sluzby z typowym wyposazeniem, ktore pozwala na utrzymanie"
  , "porzadku w calym zamku."
  ]
describeRoom _ Workshop =
  [ "Prosty warsztat, ktorego sluzba uzywa do naprawiania przedmiotow"
  , "codziennego uzytku. Jedna sciana zawiera liczne polki z narzedziami"
  , "takimi jak mlotki, pily czy obcegi. Pod druga sciana znajduja sie"
  , "sprzety do wytwarzania tkanin i znaczna ilosc lnu."
  ]
describeRoom _ DiningHall =
  [ "Piekne i reprezentatywne pomieszczenie. Podloge pokrywaja drogo wyszywane"
  , "dywany, a na scianach wisza trofea wojenne oraz dziela sztuki. Na srodku"
  , "rozciaga sie dlugi solidny stol pelny resztek po jakiejs hucznej uczcie."
  , "Nawet resztki sa tak przepelnione przepychem, ze przyciagaja twoj wzrok."
  ]
describeRoom _ Courtyard =
  [ "Dziedziniec zamkowy jest przyozdobiony licznymi krzewami i drzewami."
  , "Na srodku stoi fontanna. W oddali widac potezna brame zamkowa."
  ]
describeRoom _ Ballroom =
  [ "Wchodzisz do ogromnej sali balowej. Sadzac po licznych dekoracjach"
  , "jeszcze za dnia odbywal sie tu bal. W rogu tej ogromnej i wystawnej"
  , "sali slyszysz ciche szlochanie. Gdy podchodzisz blizej widzisz mloda"
  , "kobiete w sukni balowej, ktora placze. Jej rozpacz jest tak wielka,"
  , "ze zdecydowanie nie udalo jej sie ciebie zauwazyc."
  ]
describeRoom _ Salon =
  [ "Wystawny salon w zamku ksiecia. Pod scianami znajduja sie wysokie"
  , "az po sam sufit regaly z ksiazkami. Na srodku znajduja sie kanapy"
  , "i stoly. Na stolach leza liczne ksiazki, czesc z nich jest otwarta."
  , "Twoja uwage przykuwaja dwie dziwnie wystajace z regalu ksiazki -"
  , "jedna w kolorze niebieskim, a druga w kolorze czerwonym."
  ]
describeRoom _ ThroneRoom =
  [ "Wchodzisz do majestatycznej sali tronowej. Na podwyzszeniu stoi"
  , "imponujacy tron zdobiony zlotymi ornamentami. Na oparciu tronu"
  , "wyryte jest slonce - herb rodu Leitdorf. Sciany pokrywaja arrasy"
  , "przedstawiajace historyczne bitwy. Sala jest pusta i cicha."
  ]
describeRoom st StewardOffice =
  if Set.member StewardNeutralized (flags st)
    then [ "Pomieszczenie pelne papierologii z wyznaczona strefa sypialna."
         , "Szambelan zostal zneutralizowany i nie stanowi juz zagrozenia."
         ]
    else [ "Pomieszczenie pelne papierologii z wyznaczona strefa sypialna."
         , "Po jego obrebie chodzi szlachcic ubrany w szaty nadwornego urzednika."
         , "Zdaje sie on miec zamkniete oczy i mowic do siebie."
         , "Czyzby lunatykowal?"
         ]
describeRoom _ DukeOffice =
  [ "Ksiazecy gabinet jest jednym z najwystawniejszych pomieszczen w calym"
  , "zamku. Sciany zdobia liczne gobeliny przedstawiajace rodowe herby."
  , "Na wejsciu ustawiono zbroje rycerskie. W centralnej czesci pomieszczenia"
  , "znajduje sie potezne debowe biurko, na ktorym znajduja sie liczne papiery"
  , "i kilka roznych ksiazek. Na biurku znajduje sie takze pusta popielniczka."
  , "Nie jest to jednak zwykla popielniczka - jest to bardzo misternie zrobiony"
  , "krysztal, w ktorym wyryte sa liczne symbole."
  ]
describeRoom st FamilyQuarters =
  let calmed = Set.member DogsCalmed (flags st)
      base   = [ "Izbe rozswietla lekko lagodne swiatlo ksiezyca widocznego za oknem."
               , "W powietrzu unosi sie zapach drogich perfum."
               ]
      dogs   = if calmed
                 then [ "Psy sa zajete i nie zwracaja na ciebie uwagi." ]
                 else [ "Cisze co jakis czas przerywa dzwiek dobiegajacy z glebi komnaty."
                      , "Tam, zaraz obok zdobnego loza z baldachimem, lypie na ciebie"
                      , "para slepii sliniaccych sie psow. Zauwazaja cie i zaczynaja"
                      , "cicho warczec. Nie wygladaja na zadowolone..."
                      ]
  in base ++ dogs
describeRoom st DukeBedroom =
  if Set.member DukeAsleep (flags st)
    then [ "Sypialnia ksiecia jest cicha. Ksiaze spi twardo w swoim lozu,"
         , "najwyrazniej pijany od whiskey. Nic go teraz nie obudzi."
         ]
    else [ "Sypialnia ksiecia nie jest cichym miejscem. Z jednej strony odwrocony"
         , "tylem do ciebie stoi ksiaze, ktory z calej sily uderza co chwila"
         , "mieczem w drewniana kukle. Po przeciwnej stronie sali ustawione jest"
         , "jego loze, przy ktorym stoi stolik nocny z kielichem i dzbankiem."
         , "Jesli nie dasz sie zauwazyc zajetemu ksieciu, to moze nie wzbudzisz"
         , "zadnych podejrzen..."
         ]
describeRoom st Astrolabe =
  let base = [ "Pomieszczenie to, w przeciwienstwie do innych w zamku, nie jest zbudowane"
             , "na planie prostokata, lecz jest oparte na okregu. Na scianach wisza liczne"
             , "przyrzady sluzace prawdopodobnie do prowadzenia obliczen i obserwacji"
             , "astronomicznych. W srodkowej czesci pomieszczenia znajduje sie gigantyczny"
             , "model ukladu slonecznego."
             ]
      rope = if Set.member RopeAttached (flags st)
               then [ "Z okna zwisa lina, gotowa do zjazdu na dol." ]
               else []
  in base ++ rope
describeRoom _ CastleExit = []  -- pokoj koncowy, nie wyswietlamy opisu

-- Lista mozliwych do osiagniecia bezposrednio sasiednich pokoi
-- Drugi element to opcjonalny komunikat o blokadzie (jesli przejscie zablokowane)
exitsFrom :: GameState -> Room -> [(Room, Maybe String)]
exitsFrom st r = filter (canShow r) $ allExitsRaw st r
  where
    -- Niektore wyjscia sa ukrywane gdy nie maja sensu (np. kwatery strazy gdy zaalarmowane)
    canShow Kitchen (GuardQuarters, _) | Set.member GuardsAlerted (flags st) = False
    canShow _ _ = True

-- Pelna lista wyjsc
allExitsRaw :: GameState -> Room -> [(Room, Maybe String)]
allExitsRaw _ TopOfTower = [(MiddleOfTower, Nothing)]
allExitsRaw st MiddleOfTower =
  [ (TopOfTower, Nothing)
  , if Set.member TrapdoorCleared (flags st)
      then (BottomOfTower, Nothing)
      else (BottomOfTower, Just "Nie mozesz sie stad dostac na dol. Przejscie jest zablokowane.")
  ]
allExitsRaw _ BottomOfTower = [(Kitchen, Nothing), (MiddleOfTower, Nothing)]
allExitsRaw st Kitchen =
  let baseExits = [(BottomOfTower, Nothing), (ServantQuarters, Nothing), (DiningHall, Nothing)]
      guardExit = if Set.member GuardsAlerted (flags st)
                    then [(GuardQuarters, Just "Po ostatnim incydencie ze straznikami nie odwazysz sie tam wchodzic.")]
                    else [(GuardQuarters, Nothing)]
  in baseExits ++ guardExit
allExitsRaw _ GuardQuarters = []  -- specjalne wyjscie tylko przez ucieczke
allExitsRaw _ ServantQuarters = [(Kitchen, Nothing), (Courtyard, Nothing), (Workshop, Nothing)]
allExitsRaw _ Workshop = [(ServantQuarters, Nothing)]
allExitsRaw _ DiningHall =
  [ (Courtyard, Nothing)
  , (StewardOffice, Nothing)
  , (Ballroom, Nothing)
  , (Kitchen, Nothing)
  ]
allExitsRaw st Courtyard =
  let base = [(DiningHall, Nothing), (ServantQuarters, Nothing)]
      exit = if Set.member GateOpen (flags st)
               then if CrystalBall `elem` inventory st
                      then [(CastleExit, Nothing)]
                      else [(CastleExit, Just "Mozesz wyjsc, ale nie masz jeszcze krysztalowej kuli! Nie mozesz wrocic z pustymi rekami.")]
               else [(CastleExit, Just "Brama jest zamknieta na klucz. Potrzebujesz kluczy do bramy.")]
  in base ++ exit
allExitsRaw _ Ballroom = [(DiningHall, Nothing), (Salon, Nothing)]
allExitsRaw st Salon =
  let base = [(Ballroom, Nothing), (ThroneRoom, Nothing)]
      office = if Set.member OfficeDoorOpen (flags st)
                 then [(DukeOffice, Nothing)]
                 else [(DukeOffice, Just "Drzwi do biura ksiecia sa zamkniete na klucz.")]
  in base ++ office
allExitsRaw _ ThroneRoom = [(Salon, Nothing)]
allExitsRaw _ StewardOffice = [(DiningHall, Nothing), (FamilyQuarters, Nothing)]
allExitsRaw _ DukeOffice = [(Salon, Nothing), (DukeBedroom, Nothing)]
allExitsRaw st FamilyQuarters =
  let base = [(StewardOffice, Nothing)]
      bed  = if Set.member DogsCalmed (flags st)
               then [(DukeBedroom, Nothing)]
               else [(DukeBedroom, Just "Psy blokuja przejscie do sypialni ksiecia. Musisz je jakos uspokoic.")]
  in base ++ bed
allExitsRaw _ DukeBedroom = [(FamilyQuarters, Nothing), (DukeOffice, Nothing), (Astrolabe, Nothing)]
allExitsRaw st Astrolabe =
  let base = [(DukeBedroom, Nothing)]
      exit = if Set.member RopeAttached (flags st)
               then if CrystalBall `elem` inventory st
                      then [(CastleExit, Nothing)]
                      else [(CastleExit, Just "Mozesz zjechac po linie, ale nie masz krysztalowej kuli!")]
               else [(CastleExit, Just "Okno jest zbyt wysoko. Potrzebujesz liny zeby sie spuscic.")]
  in base ++ exit
allExitsRaw _ CastleExit = []

-- Sprawdza czy mozna przejsc do podanego pokoju
-- Zwraca Right () gdy mozna, Left komunikat gdy nie mozna.
canMoveTo :: GameState -> Room -> Either String Room
canMoveTo st target =
  let here = currentRoom st
      exits = allExitsRaw st here
  in case lookup target exits of
       Just Nothing      -> Right target
       Just (Just msg)   -> Left msg
       Nothing           -> Left ("Nie mozesz stad przejsc do: " ++ roomKey target)

-- Czy pokoj mozna przeszukac (zalezy od stanu, np. swiatla)
canSearch :: GameState -> Room -> Bool
canSearch st r = case r of
  TopOfTower      -> True
  MiddleOfTower   -> Set.member LightedMiddleTower (flags st)
  Kitchen         -> True
  ServantQuarters -> True
  Workshop        -> True
  DiningHall      -> True
  Courtyard       -> True
  Ballroom        -> True
  Salon           -> True
  StewardOffice   -> True
  FamilyQuarters  -> Set.member DogsCalmed (flags st)
  DukeBedroom     -> Set.member DukeAsleep (flags st)
  _               -> False

-- Lista dodatkowych akcji dostepnych w pokoju (z opisem)
-- Zwracane sa pary (klucz_akcji, opis_dla_uzytkownika)
additionalActions :: GameState -> Room -> [(String, String)]
additionalActions _ TopOfTower =
  [("wyjdz_oknem", "wyjdz_oknem.        - Wyjdz oknem (opusc zamek)")]
additionalActions st Kitchen =
  if Set.member GuardsApproaching (flags st)
    then [ ("ukryj_w_kotle",    "ukryj_w_kotle.      - Ukryj sie w kotle (0 min)")
         , ("ukryj_pod_stolem", "ukryj_pod_stolem.   - Ukryj sie pod stolem (0 min)")
         , ("ukryj_w_piecu",    "ukryj_w_piecu.      - Ukryj sie w piecu (0 min)")
         ]
    else []
additionalActions st ServantQuarters =
  if not (Set.member MaidOutfitWorn (flags st))
    then [("ubierz_stroj", "ubierz_stroj.       - Ubierz stroj pokojowki (2 min)")]
    else []
additionalActions st Workshop =
  let line = if Rope `notElem` inventory st
               then [("plec_line", "plec_line.          - Dokoncz plecenie liny (4 min)")]
               else []
      sharp = if Dagger `elem` inventory st && not (Set.member DaggerSharpened (flags st))
                then [("naostrz_sztylet", "naostrz_sztylet.    - Naostrz sztylet (3 min)")]
                else []
  in line ++ sharp
additionalActions _ DiningHall =
  [ ("skosztuj_jedzenie", "skosztuj_jedzenie.  - Skosztuj jedzenia ze stolu (3 min)")
  , ("usiadz_na_tronie",  "usiadz_na_tronie.   - Usiadz na tronie (2 min)")
  ]
additionalActions _ Courtyard =
  [ ("usiadz_na_lawce",    "usiadz_na_lawce.    - Usiadz na lawce (2 min)")
  , ("zobacz_brame",       "zobacz_brame.       - Obejrzyj brame zamkowa (2 min)")
  , ("spacer_po_ogrodach", "spacer_po_ogrodach. - Przejdz sie po ogrodach (3 min)")
  ]
additionalActions _ Ballroom =
  [("porozmawiaj", "porozmawiaj.        - Porozmawiaj z ksiezniczka (5 min)")]
additionalActions _ Salon =
  [ ("wysun_czerwona", "wysun_czerwona.     - Wysun czerwona ksiazke (1 min)")
  , ("wysun_niebieska", "wysun_niebieska.    - Wysun niebieska ksiazke (1 min)")
  ]
additionalActions _ DukeOffice =
  [("czytaj_ksiazke", "czytaj_ksiazke.     - Zacznij czytac ksiazke (?? min)")]
additionalActions st DukeBedroom =
  let fight = if not (Set.member DukeAsleep (flags st))
                then [("zmierz_sie", "zmierz_sie.         - Zmierz sie z ksieciem (0 min)")]
                else []
      pass  = if Set.member SecretPassageFound (flags st)
                then [("uzyj_przejscia", "uzyj_przejscia.     - Skorzystaj z tajnego przejscia (0 min)")]
                else []
  in fight ++ pass
additionalActions _ Astrolabe =
  [ ("zbadaj_merkurego", "zbadaj_merkurego.   - Zbadaj model Merkurego (2 min)")
  , ("zbadaj_wenus",     "zbadaj_wenus.       - Zbadaj model Wenus (2 min)")
  , ("zbadaj_ziemie",    "zbadaj_ziemie.      - Zbadaj model Ziemi (2 min)")
  , ("zbadaj_marsa",     "zbadaj_marsa.       - Zbadaj model Marsa (2 min)")
  , ("zbadaj_jowisza",   "zbadaj_jowisza.     - Zbadaj model Jowisza (2 min)")
  , ("zbadaj_saturna",   "zbadaj_saturna.     - Zbadaj model Saturna (2 min)")
  , ("zbadaj_urana",     "zbadaj_urana.       - Zbadaj model Urana (2 min)")
  , ("zbadaj_neptuna",   "zbadaj_neptuna.     - Zbadaj model Neptuna (2 min)")
  , ("zbadaj_ksiezyc",   "zbadaj_ksiezyc.     - Zbadaj model Ksiezyca (2 min)")
  , ("zbadaj_slonce",    "zbadaj_slonce.      - Zbadaj model Slonca (2 min)")
  ]
additionalActions st FamilyQuarters =
  if Set.member DogsCalmed (flags st) && Set.member FamilyQuarters (searchedRooms st)
    then [("kolysanka", "kolysanka.          - Zaspiewaj kolysanke dzieciom (3 min)")]
    else []
additionalActions _ _ = []
