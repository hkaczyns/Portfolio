-- Modul Actions zawiera logike wszystkich akcji gracza:
-- ruch (handleGo), uzycie przedmiotu (handleUse), przeszukanie (handleSearch),
-- akcje specjalne dla pokoi (handleSpecialAction) oraz wyswietlanie pokoju (showLook).
--
-- Kazda funkcja przyjmuje 'GameState' i zwraca '(GameState, [String])',
-- gdzie [String] to linie do wypisania uzytkownikowi.
module Actions
  ( handleGo
  , handleUse
  , handleSearch
  , handleSpecialAction
  , handleLook
  , handleInventory
  , handleTimeCheck
  , decrementTime
  , showRoomFully
  , gameOver
  , winning
  ) where

import Data.List (sortBy)
import Data.Ord (comparing)
import qualified Data.Set as Set
import Types
import World
import Dialog (startConversation)

-- Pomocnicze: zarzadzanie czasem, flagami, ekwipunkiem

-- Odejmuje n minut od pozostalego czasu.
-- Tutorial (przed wejsciem na parter wiezy) nie zlicza czasu.
-- Gdy czas zejdzie do 0 lub mniej - gra konczy sie przegrana.
decrementTime :: Int -> GameState -> (GameState, [String])
decrementTime n st
  | not (Set.member TutorialDone (flags st)) = (st, [])  -- tutorial nie zlicza czasu
  | otherwise =
      let newTime = timeLeft st - n
          st'     = st { timeLeft = newTime }
      in if newTime <= 0
           then ( gameOver st' { timeLeft = 0 }
                , [ ""
                  , horizontalLine
                  , "Slyszysz przejmujacy spiew koguta! Zamek zaczyna sie budzic."
                  , "Sluzba wstaje, straze patroluja korytarze. Nie masz juz dokad uciec."
                  , "Twoja misja zakonczyla sie niepowodzeniem."
                  , horizontalLine
                  ]
                )
           else (st', [])

-- Dodaje flage do stanu.
addFlag :: Flag -> GameState -> GameState
addFlag f st = st { flags = Set.insert f (flags st) }

-- Usuwa flage ze stanu.
removeFlag :: Flag -> GameState -> GameState
removeFlag f st = st { flags = Set.delete f (flags st) }

-- Dodaje przedmiot do ekwipunku.
addItem :: Item -> GameState -> GameState
addItem it st = st { inventory = it : inventory st }

-- Usuwa przedmiot z ekwipunku.
removeItem :: Item -> GameState -> GameState
removeItem it st = st { inventory = filter (/= it) (inventory st) }

-- Sprawdza czy gracz posiada przedmiot.
has :: Item -> GameState -> Bool
has it st = it `elem` inventory st

-- Sprawdza flage.
hasFlag :: Flag -> GameState -> Bool
hasFlag f st = Set.member f (flags st)

-- Konczy gre z komunikatem przegranej (gameActive := False).
gameOver :: GameState -> GameState
gameOver st = st { gameActive = False }

-- Konczy gre z komunikatem wygranej.
winning :: GameState -> GameState
winning = gameOver

-- Wyswietlanie: rozejrzyj sie, ekwipunek, czas

-- Pelne wyswietlenie pokoju: nazwa, opis, czas, wyjscia, akcje, ekwipunek.
showRoomFully :: GameState -> [String]
showRoomFully st =
  let r          = currentRoom st
      header     = ["", horizontalLine, roomName r, horizontalLine]
      desc       = describeRoom st r
      timeLine   = if hasFlag TutorialDone st
                     then ["  [Pozostaly czas: " ++ show (timeLeft st) ++ " min]"]
                     else []
      exitsHdr   = ["", "Przejscia:"]
      exitsList  = formatExits st
      actsHdr    = ["Akcje dodatkowe:"]
      actsList   = let acts = additionalActions st (currentRoom st)
                   in if null acts
                        then ["  (brak)"]
                        else map (("  " ++) . snd) acts
      searchInfo = if not (Set.member r (searchedRooms st)) && canSearch st r
                     then ["Przeszukiwanie:", "  przeszukaj.  (" ++ show searchCost ++ " min)"]
                     else []
      misc       = [ "Ekwipunek:"
                   , "  ekwipunek.          - Pokaz ekwipunek"
                   , "  uzyj <przedmiot>.   - Uzyj przedmiotu (0 min)"
                   , "Inne:"
                   , "  czas.               - Sprawdz pozostaly czas"
                   , "  rozejrzyj.          - Rozejrzyj sie ponownie"
                   , "  instrukcje.         - Pokaz instrukcje"
                   ]
  in header ++ desc ++ timeLine ++ exitsHdr ++ exitsList
     ++ searchInfo ++ actsHdr ++ actsList ++ misc

-- Formatuje liste wyjsc do wyswietlenia.
formatExits :: GameState -> [String]
formatExits st =
  let r = currentRoom st
  in if r == GuardQuarters
       then ["  Brak - musisz sie wydostac!"]
       else case exitsFrom st r of
              [] -> ["  (brak)"]
              xs -> let visible = [ x | x <- xs, fst x /= CastleExit
                                                || hasFlag GateOpen st
                                                || hasFlag RopeAttached st ]
                        targets = if null visible then xs else visible
                    in [ "  idz " ++ keyOf t ++ ".  (" ++ show movementCost ++ " min)"
                       | (t, _) <- sortBy (comparing fst) targets ]
  where
    keyOf TopOfTower      = "szczyt_wiezy"
    keyOf MiddleOfTower   = "srodek_wiezy"
    keyOf BottomOfTower   = "parter_wiezy"
    keyOf Kitchen         = "kuchnia"
    keyOf GuardQuarters   = "kwatery_strazy"
    keyOf ServantQuarters = "kwatery_sluzby"
    keyOf Workshop        = "warsztat"
    keyOf DiningHall      = "sala_biesiadna"
    keyOf Courtyard       = "dziedziniec"
    keyOf Ballroom        = "sala_balowa"
    keyOf Salon           = "salon"
    keyOf ThroneRoom      = "sala_tronowa"
    keyOf StewardOffice   = "biuro_szambelana"
    keyOf DukeOffice      = "biuro_ksiecia"
    keyOf FamilyQuarters  = "kwatery_rodziny"
    keyOf DukeBedroom     = "sypialnia_ksiecia"
    keyOf Astrolabe       = "astrolabium"
    keyOf CastleExit      = "wyjscie_z_zamku"

-- Obsluga komendy 'rozejrzyj_sie' - 'look'.
handleLook :: GameState -> (GameState, [String])
handleLook st = (st, showRoomFully st)

-- Obsluga komendy 'ekwipunek'.
handleInventory :: GameState -> (GameState, [String])
handleInventory st =
  let header = ["=== EKWIPUNEK ===", "<wpisz nazwe przedmiotu w <> by uzyc>"]
      items  = case inventory st of
                 [] -> ["  (pusty)"]
                 xs -> map (\i -> "  - " ++ itemName i) xs
      footer = ["================="]
  in (st, header ++ items ++ footer)

-- Obsluga komendy 'czas'.
handleTimeCheck :: GameState -> (GameState, [String])
handleTimeCheck st
  | hasFlag TutorialDone st = (st, [" Pozostaly czas: " ++ show (timeLeft st) ++ " min"])
  | otherwise               = (st, [" Pozostaly czas: ???"])

-- Ruch miedzy pokojami

-- Obsluga komendy 'idz <pokoj>'.
-- Sprawdza ograniczenia (np. zaalarmowane straze, blokady, niezneutralizowany szambelan)
-- i jesli wszystko ok - przenosi gracza, odejmuje czas, wywoluje wejscie do nowego pokoju.
handleGo :: Room -> GameState -> (GameState, [String])
handleGo target st
  | not (gameActive st) =
      (st, ["Gra sie zakonczyla. Wpisz 'restart' aby zaczac od nowa."])
  | hasFlag GuardsApproaching st =
      (st, [ "Straze nadchodza! Nie masz czasu na ucieczke! Musisz sie ukryc!"
           , "Dostepne akcje: ukryj_w_kotle / ukryj_pod_stolem / ukryj_w_piecu"
           , "Lub uzyj: uzyj bomba_dymna"
           ])
  | hasFlag StewardAwoken st =
      (st, [ "Szambelan na ciebie patrzy! Musisz zareagowac!"
           , "Uzyj przedmiotu: uzyj sztylet / uzyj bomba_dymna / uzyj lina"
           ])
  | otherwise =
      case canMoveTo st target of
        Left msg -> (st, [msg])
        Right _  -> moveAndProcess target st

-- Wykonuje fizyczne przejscie do pokoju oraz obsluguje wszystkie zdarzenia
-- specjalne zwiazane z wejsciem (alarm w kwaterach strazy, wygrana, tutorial).
moveAndProcess :: Room -> GameState -> (GameState, [String])
moveAndProcess target st =
  let st1            = st { currentRoom = target }
      (st2, timeMsg) = decrementTime movementCost st1
  in if not (gameActive st2)
       then (st2, timeMsg)  -- czas sie skonczyl
       else handleEnterRoom st2 timeMsg

-- Specjalne zdarzenia przy wchodzeniu do pokoju.
handleEnterRoom :: GameState -> [String] -> (GameState, [String])
handleEnterRoom st prefix
  | currentRoom st == GuardQuarters = handleGuardQuartersEnter st prefix
  | currentRoom st == CastleExit    = handleVictory st prefix
  | currentRoom st == BottomOfTower && not (hasFlag VisitedBottomOfTower st) =
      let st' = addFlag TutorialDone (addFlag VisitedBottomOfTower st)
          (_, look) = handleLook st'
          tutMsg = [ ""
                   , "** Zerkniecie na zegarek mowi jasno - masz okolo 2 godziny zanim zamek **"
                   , "** zacznie sie budzic. Kazdy ruch kosztuje cenny czas! **"
                   , ""
                   ]
      in (st', prefix ++ look ++ tutMsg)
  | otherwise = let (_, look) = handleLook st in (st, prefix ++ look)

-- Wejscie do kwater strazy - pulapka.
-- Bez bomby dymnej - przegrana, z bomba dymna - wymagane uzycie w nastepnej komendzie.
handleGuardQuartersEnter :: GameState -> [String] -> (GameState, [String])
handleGuardQuartersEnter st prefix =
  let st' = addFlag GuardsAlerted st
      desc = describeRoom st' GuardQuarters
      hdr  = ["", horizontalLine, roomName GuardQuarters, horizontalLine]
      tip  = if has SmokeBomb st'
               then [ ""
                    , "Masz bombe dymna! Szybko wpisz: uzyj bomba_dymna"
                    ]
               else [ ""
                    , horizontalLine
                    , "Nie masz niczego, czym moglbys sie uratowac!"
                    , "Straze cie pojmaly!"
                    , horizontalLine
                    ]
      finalSt = if has SmokeBomb st' then st' else gameOver st'
  in (finalSt, prefix ++ hdr ++ desc ++ tip)

-- Obsluga zwyciestwa - wyjscie z zamku z krysztalowa kula.
handleVictory :: GameState -> [String] -> (GameState, [String])
handleVictory st prefix =
  let msg = [ ""
            , horizontalLine
            , "*****************************************************"
            , "*                   WYGRANA!                        *"
            , "*****************************************************"
            , horizontalLine
            , ""
            , "Udalo ci sie! Z krysztalowa kula bezpiecznie schowana pod plaszczem"
            , "wymykasz sie z zamku w ciemnosc nocy. Averheim spi, nie wiedzac"
            , "ze wlasnie dokonano jednego z najsmielszych wlaman w historii."
            , ""
            , "Reginald znika w mroku uliczek, a krysztalowa kula mieni sie"
            , "delikatnie w swietle ostatnich gwiazd. Zlecenie wykonane."
            , "Czeka cie sowita nagroda."
            , ""
            , "Pozostaly czas: " ++ show (timeLeft st) ++ " minut."
            , ""
            , "Gratulacje! Ukonczyles gre \"Krysztalowa Kula\"!"
            , horizontalLine
            ]
  in (winning st, prefix ++ msg)

-- Przeszukanie pomieszczenia

-- Obsluga komendy 'przeszukaj'.
handleSearch :: GameState -> (GameState, [String])
handleSearch st
  | not (gameActive st)              = (st, ["Gra sie zakonczyla."])
  | hasFlag GuardsApproaching st     = (st, ["Nie masz czasu na przeszukiwanie! Straze nadchodza!"])
  | hasFlag StewardAwoken st         = (st, ["Nie czas na przeszukiwanie! Szambelan na ciebie patrzy!"])
  | Set.member (currentRoom st) (searchedRooms st) =
      (st, ["Juz przeszukales to pomieszczenie."])
  | not (canSearch st (currentRoom st)) =
      (st, ["Nie mozesz przeszukac tego pomieszczenia."])
  | otherwise =
      let r            = currentRoom st
          st1          = st { searchedRooms = Set.insert r (searchedRooms st) }
          (st2, tMsg)  = decrementTime searchCost st1
      in if not (gameActive st2)
           then (st2, tMsg)
           else let (st3, sMsg) = applySearchEffect r st2
                in (st3, tMsg ++ sMsg)

-- Efekt przeszukania konkretnego pokoju (znajdowanie przedmiotow, alarmy, itp).
applySearchEffect :: Room -> GameState -> (GameState, [String])
applySearchEffect TopOfTower st =
  ( st
  , [ ""
    , "Przeszukujac pokoj, znajdujesz wielki zdobiony herb ksiecia z namalowanym"
    , "zlota farba sloncem pelnym gniewu. Ciekawe..."
    , ""
    , "** UWAGA: Przeszukiwanie pokoju generuje halas! Badz ostrozny! **"
    ]
  )
applySearchEffect MiddleOfTower st =
  ( addFlag TrapdoorFound st
  , [ ""
    , "Przy swietle swieczki dostrzegasz przysypana meblami zapadnie w podlodze!"
    , "Wyglada na to, ze prowadzi na dol. Wymaga odgruzowania."
    , ""
    , "** UWAGA: Przeszukiwanie generuje halas! Na szczescie tutaj nikogo nie ma. **"
    ]
  )
applySearchEffect Kitchen st =
  ( addFlag GuardsApproaching (addFlag GuardsAlerted (addItem GnawedBones st))
  , [ ""
    , "Przeszukujac kuchnie, znajdujesz nadgryzione przez psy kosci."
    , "Zabierasz je do ekwipunku."
    , ""
    , "** Nagle slyszysz kroki! Straznicy z kwatery strazy uslyszeli halas **"
    , "** i ida sprawdzic co sie dzieje! Nie masz czasu uciekac do innego **"
    , "** pokoju - musisz sie ukryc TUTAJ! **"
    , ""
    , "Dostepne akcje:"
    , "  ukryj_w_kotle      - Ukryj sie w kotle"
    , "  ukryj_pod_stolem   - Ukryj sie pod stolem"
    , "  ukryj_w_piecu      - Ukryj sie w piecu"
    , "Lub uzyj: uzyj bomba_dymna"
    ]
  )
applySearchEffect ServantQuarters st =
  ( addItem GoldenKey st
  , [ ""
    , "Przeszukujac pokoj sluzby, znajdujesz klucz w jednej z szuflad."
    , "Wyglada, jakby pasowal do drzwi z solidnym zamkiem..."
    , ""
    , "** Przeszukiwanie generuje halas! Miej sie na bacznosci. **"
    ]
  )
applySearchEffect Workshop st =
  (st, ["", "Przeszukujesz warsztat, ale nie znajdujesz nic ciekawego."])
applySearchEffect DiningHall st =
  ( st
  , [ ""
    , "Przygladajac sie uwazniej scianom, dostrzegasz gobeliny z herbem slonca..."
    , ""
    , "** Przeszukiwanie generuje halas! **"
    ]
  )
applySearchEffect Courtyard st =
  ( addItem SmallCoin st
  , [ ""
    , "Przeszukujac trawe wokol fontanny, znajdujesz mala monete,"
    , "ktora ktos zgubil. Zabierasz ja."
    , ""
    , "** Przeszukiwanie generuje halas! **"
    ]
  )
applySearchEffect Ballroom st =
  (st, ["", "Przeszukujesz sale balowa, ale nie znajdujesz nic uzytecznego."])
applySearchEffect Salon st =
  ( addItem Cigar st
  , [ ""
    , "Przeszukujac ksiazki rozrzucone po pokoju, znajdujesz w polowie"
    , "wypalone cygaro. Zabierasz je - moze sie przyda."
    , ""
    , "** Przeszukiwanie generuje halas! **"
    ]
  )
applySearchEffect StewardOffice st =
  if hasFlag StewardNeutralized st
    then (st, ["", "Przeszukujesz stosy papierow ale nie znajdujesz nic wartego uwagi."])
    else
      ( addFlag StewardAwoken st
      , [ ""
        , "Przeszukujac biuro, przypadkowo przewracasz stos dokumentow!"
        , "Halas budzi szambelana z lunatykowania!"
        , ""
        , "\"Co?! Kto tu jest?! STRAZE!!\" - krzyczy szambelan."
        , "Musisz natychmiast zareagowac!"
        , ""
        , "Szybko! Uzyj przedmiotu: uzyj sztylet / uzyj bomba_dymna / uzyj lina"
        ]
      )
applySearchEffect FamilyQuarters st =
  ( st
  , [ ""
    , "Za zaslona znajdujesz spiace w swoich lozeczkach dzieci ksiecia."
    , "Spia spokojnie, slodko pochrapujac."
    ]
  )
applySearchEffect DukeBedroom st =
  ( addFlag SecretPassageFound st
  , [ ""
    , "Przy chrapiacym glosno ksieciu skradasz sie wzdluz sciany."
    , "Za jedna z tkanin zdobiacych sciane wyczuwasz palcami"
    , "ukryte wciecie. Naciskasz - fragment muru odsuwa sie bezglosnie,"
    , "ukazujac waskie przejscie, ktorym wieje nocnym chlodem."
    , "Tajne przejscie prowadzi wprost poza mury zamku!"
    ]
  )
applySearchEffect _ st = (st, ["", "Nie znajdujesz nic ciekawego."])

-- Uzycie przedmiotow

-- Obsluga komendy 'uzyj <przedmiot>'.
-- Najpierw sprawdza czy gracz ma przedmiot, potem dopasowuje (przedmiot, pokoj, stan).
handleUse :: Item -> GameState -> (GameState, [String])
handleUse it st
  | not (gameActive st) = (st, ["Gra sie zakonczyla."])
  | not (has it st)     = (st, ["Nie masz tego przedmiotu w ekwipunku."])
  | otherwise           = useItem it st

-- Glowna logika uzywania przedmiotow.
-- Stosuje "best-match": pasuje (przedmiot, pokoj, kontekst) - dopiero pozniej domyslne.
useItem :: Item -> GameState -> (GameState, [String])

-- Srodek wiezy: swieczka zapala swiatlo, lom odgruzowuje zapadnie
useItem Candle st
  | currentRoom st == MiddleOfTower && not (hasFlag LightedMiddleTower st) =
      ( addFlag LightedMiddleTower st
      , [ "Zapalasz swieczke. Pomieszczenie rozswietla sie cieplym blaskiem."
        , "Teraz mozesz dokladnie obejrzec to, co sie tu znajduje."
        ]
      )
useItem Crowbar st
  | currentRoom st == MiddleOfTower && not (hasFlag LightedMiddleTower st) =
      (st, ["Jest zbyt ciemno, zeby uzywac lomu. Potrzebujesz swiatla."])
useItem Crowbar st
  | currentRoom st == MiddleOfTower
      && hasFlag LightedMiddleTower st
      && not (hasFlag TrapdoorFound st) =
      (st, [ "Machasz lomem w ciemnosci, ale nie wiesz czego szukac."
           , "Moze powinienes najpierw przeszukac pomieszczenie?"
           ])
useItem Crowbar st
  | currentRoom st == MiddleOfTower
      && hasFlag TrapdoorFound st
      && not (hasFlag TrapdoorCleared st) =
      ( addFlag TrapdoorCleared st
      , [ "Chwytasz lom i z calej sily odgruzowujesz zapadnie."
        , "Po chwili ciezkiej pracy przejscie na dol jest wolne!"
        ]
      )

-- Kuchnia: bomba dymna gdy straze nadchodza
useItem SmokeBomb st
  | currentRoom st == Kitchen && hasFlag GuardsApproaching st =
      let st' = removeItem SmokeBomb (removeFlag GuardsApproaching st)
      in (st', [ "Rzucasz bombe dymna pod nogi wchodzacym straznikom!"
               , "Gesty dym wypelnia kuchnie. Straze kasla i nie widza nic."
               , "Masz chwile na ucieczke!"
               , ""
               , "Dokad uciekasz?"
               , "  idz kwatery_sluzby"
               , "  idz sala_biesiadna"
               ])

-- Kwatery strazy: bomba dymna ratuje przed pojmaniem
useItem SmokeBomb st
  | currentRoom st == GuardQuarters =
      let st' = addFlag GuardsAlerted (removeItem SmokeBomb st)
              { currentRoom = Kitchen }  -- automatyczna ucieczka do kuchni
      in (st', [ "Rzucasz bombe dymna prosto w zblizajacych sie straznikow!"
               , "Gesty dym wypelnia pomieszczenie. W zamieszaniu masz szanse uciec!"
               , ""
               , "Wycofujesz sie do kuchni."
               ])

-- Biuro szambelana: rozne sposoby neutralizacji
useItem Dagger st
  | currentRoom st == StewardOffice && not (hasFlag StewardNeutralized st) =
      let st' = addFlag StewardNeutralized
              $ removeFlag StewardAwoken st
      in (st', [ "Wyciagasz sztylet i cichym, precyzyjnym ruchem pozbywasz sie szambelana."
               , "To brudna robota, ale konieczna. Juz nie stanowi zagrozenia."
               ])
useItem SharpDagger st
  | currentRoom st == StewardOffice && not (hasFlag StewardNeutralized st) =
      let st' = addFlag StewardNeutralized
              $ removeFlag StewardAwoken st
      in (st', [ "Wyciagasz naostrzony sztylet i cichym, precyzyjnym ruchem pozbywasz"
               , "sie szambelana. Ostrze wchodzi jak w maslo. Juz nie stanowi zagrozenia."
               ])
useItem SmokeBomb st
  | currentRoom st == StewardOffice && not (hasFlag StewardNeutralized st) =
      let st' = addFlag StewardNeutralized
              $ removeFlag StewardAwoken
              $ removeItem SmokeBomb st
      in (st', [ "Rzucasz bombe dymna. Gesty dym wypelnia pomieszczenie."
               , "Szambelan kasle, potyka sie i traci przytomnosc. Juz ci nie zagrozi."
               ])
useItem Rope st
  | currentRoom st == StewardOffice && not (hasFlag StewardNeutralized st) =
      let st' = addFlag StewardNeutralized
              $ removeFlag StewardAwoken
              $ removeItem Rope st
      in (st', [ "Podchodzisz cicho do lunatykujacego szambelana i sprawnie wiazesz go lina."
               , "Knebluesz mu usta szmatka ze stolika. Juz ci nie zagrozi."
               ])

-- Warsztat: swieczka znajduje medalion slonca
useItem Candle st
  | currentRoom st == Workshop && not (has SunMedallion st) =
      ( addItem SunMedallion st
      , [ "Zapalasz swieczke i rozgladasz sie uwaznie. Nagle dostrzegasz"
        , "blysk w posadzce. Pochylasz sie - jest to drobny medalik"
        , "przedstawiajacy wizerunek slonca. Zabierasz go."
        ]
      )

-- Kwatery rodziny: kosci/zabawka uspokajaja psy, inne - smierc
useItem GnawedBones st
  | currentRoom st == FamilyQuarters && not (hasFlag DogsCalmed st) =
      let st' = addFlag DogsCalmed $ removeItem GnawedBones st
      in (st', [ "Szybkim ruchem wyjmujesz kosci spod pazuchy i rzucasz je na podloge."
               , "Rozwscieczone psy natychmiast traca toba zainteresowanie,"
               , "ze smakiem rzucajac sie na kosci."
               ])
useItem DogToy st
  | currentRoom st == FamilyQuarters && not (hasFlag DogsCalmed st) =
      let st' = addFlag DogsCalmed $ removeItem DogToy st
      in (st', [ "Aport! Rzucasz pluszowego bobra w kat pokoju. Psy, uradowane,"
               , "pedza za zabawka. Jeden z nich chwyta pluszaka, a pozostale"
               , "z werwa probuja mu go wyrwac. Warczenie ustaje, a znad loza"
               , "wystaja jedynie wesolo merdajace ogony. Psy kompletnie zapominaja"
               , "o twoim istnieniu."
               ])
-- jakikolwiek inny przedmiot uzyty na wscieklych psach - smierc
useItem _ st
  | currentRoom st == FamilyQuarters && not (hasFlag DogsCalmed st) =
      let st' = gameOver st
      in (st', [ ""
               , horizontalLine
               , "Kosztowny blad..."
               , ""
               , "Rozwscieczone psy rzucaja sie na ciebie. Kly pierwszego psa zatapiaja"
               , "sie w twojej lewej lydce, a ty slyszysz tylko chrzpot wlasnych"
               , "pekajacych sciegien. Czujesz nagly, przeszywajacy bol, ktory zwala"
               , "cie z nog. Z jekiem upadasz na kolana, widzac jak drugi pies juz"
               , "dociera do ciebie. Z glosnym charknieciem chwyta cie za gardlo."
               , "Czujesz cuchnacy oddech, a lepka struga psiej sliny splywa na twoj"
               , "policzek. Probujesz krzyknac, ale z twojego gardla nie wydobywa sie"
               , "zaden dzwiek. Krew tryska na drogi jedwabny dywan."
               , "Nie czujesz juz nawet bolu."
               , ""
               , "Ostatnie, co widzisz przed zapadnieciem calkowitej ciemnosci, to maly,"
               , "spiacy chlopiec, ktory powoli otwiera oczy, patrzy sie na ciebie"
               , "wielkimi zrenicami, i cieniutkim glosem krzyczy \"Fafik!\"..."
               , horizontalLine
               , "Zostales rozszarpany zywcem przez psy ksiecia."
               ])

-- Sypialnia ksiecia: whiskey usypia ksiecia
useItem WhiskeyBottle st
  | currentRoom st == DukeBedroom && not (hasFlag DukeAsleep st) =
      let st' = addFlag DukeAsleep $ removeItem WhiskeyBottle st
      in (st', [ "Skradasz sie cicho do stolika nocnego i dolewasz whiskey do dzbanka"
               , "z napojem ksiecia. Ksiaze jest tak pochloniety treningiem, ze nic"
               , "nie zauwaza. Gdy wroci do picia, twarda whiskey szybko go uspi."
               ])

-- Biuro ksiecia: cygaro odblokowuje popielniczke z kluczami
useItem Cigar st
  | currentRoom st == DukeOffice =
      let st' = addItem IronKey $ removeItem Cigar st
      in (st', [ "Odkladasz cygaro do misternej popielniczki. Nagle zdajesz sobie sprawe,"
               , "ze posiada ona drugie dno! Gdy zdejmujesz gorna czesc, twoim oczom"
               , "ukazuja sie ciezkie zeliwne klucze..."
               , "Zabierasz je natychmiast!"
               ])

-- Salon: zloty klucz otwiera drzwi do biura ksiecia
useItem GoldenKey st
  | currentRoom st == Salon && not (hasFlag OfficeDoorOpen st) =
      ( addFlag OfficeDoorOpen st
      , [ "Przekrecasz klucz w zamku drzwi prowadzacych do biura ksiecia."
        , "Slychac cichy trzask - drzwi sa teraz otwarte!"
        ]
      )

-- Dziedziniec: moneta do fontanny, zeliwny klucz do bramy
useItem SmallCoin st
  | currentRoom st == Courtyard =
      ( removeItem SmallCoin st
      , [ "Wrzucasz monete do fontanny. Moneta z cichym pluskiem znika w wodzie."
        , "Moze przyniesie szczescie?"
        ]
      )
useItem IronKey st
  | currentRoom st == Courtyard && not (hasFlag GateOpen st) =
      ( addFlag GateOpen st
      , [ "Wkladasz klucze do zamka bramy i przekrecasz. Z metalicznym zgrzytem"
        , "brama uchyla sie. Droga ucieczki jest otwarta!"
        ]
      )

-- Astrolabium: lina do okna
useItem Rope st
  | currentRoom st == Astrolabe && not (hasFlag RopeAttached st) =
      let st' = addFlag RopeAttached $ removeItem Rope st
      in (st', [ "Mocujesz line przy oknie. Teraz mozesz bezpiecznie zjechac na dol"
               , "i wydostac sie z zamku!"
               ])

-- Domyslne uzycie - brak efektu w tym miejscu
useItem it st = (st, ["Uzycie '" ++ itemDisplayName it ++ "' nie daje zadnego efektu w tym miejscu."])

-- Akcje specjalne (komendy dedykowane pokojom)

-- Obsluga akcji specjalnych (np. "naostrz_sztylet", "ubierz_stroj", "zbadaj_slonce").
handleSpecialAction :: String -> GameState -> (GameState, [String])
handleSpecialAction key st
  | not (gameActive st) = (st, ["Gra sie zakonczyla."])
  | otherwise           = applySpecialAction key st

applySpecialAction :: String -> GameState -> (GameState, [String])

-- Szczyt wiezy: wyjdz oknem (alternatywne zakonczenie)
applySpecialAction "wyjdz_oknem" st
  | currentRoom st == TopOfTower && has CrystalBall st = winningWindow st
  | currentRoom st == TopOfTower =
      (st, [ "Mozesz wyjsc oknem, ale nie masz jeszcze krysztalowej kuli!"
           , "Nie mozesz wrocic z pustymi rekami."
           ])
  | otherwise = (st, ["Nie jestes na szczycie wiezy."])

-- Kuchnia: ukrywanie sie przed straznikami
applySpecialAction "ukryj_w_kotle" st
  | currentRoom st == Kitchen && hasFlag GuardsApproaching st =
      ( removeFlag GuardsApproaching st
      , [ "Wskakujesz do wielkiego kotla i zamykasz pokrywe!"
        , "Straze wchodza do kuchni, rozgladaja sie, burca cos pod nosem"
        , "i po chwili wychodza. Udalo sie!"
        , ""
        , "Wychodzisz z kotla. Mozesz teraz bezpiecznie przejsc dalej."
        ]
      )
  | otherwise = (st, ["Nie ma powodu, zeby chowac sie w kotle."])

applySpecialAction "ukryj_pod_stolem" st
  | currentRoom st == Kitchen && hasFlag GuardsApproaching st =
      ( gameOver st
      , [ ""
        , horizontalLine
        , "Chowasz sie pod stolem, ale niestety twoja noga wystaje."
        , "Jeden ze straznikow zauwaza cie natychmiast."
        , "\"A kogo my tu mamy?!\" - krzyczy straznik, wyciagajac cie za noge."
        , "Zostajesz pojmany przez straze zamkowa."
        , horizontalLine
        ]
      )
  | otherwise = (st, ["Nie ma powodu, zeby chowac sie pod stolem."])

applySpecialAction "ukryj_w_piecu" st
  | currentRoom st == Kitchen && hasFlag GuardsApproaching st =
      ( removeFlag GuardsApproaching st
      , [ "Wciskasz sie do wychlodzonego pieca! Na szczescie nie pali sie w nim ogien."
        , "Straze wchodza, rozgladaja sie i po chwili wychodza mruczac o szczurach."
        , "Udalo sie!"
        , ""
        , "Wychodzisz z pieca caly w sadzy. Mozesz przejsc dalej."
        ]
      )
  | otherwise = (st, ["Nie ma powodu, zeby chowac sie w piecu."])

-- Kwatery sluzby: zaloz stroj pokojowki
applySpecialAction "ubierz_stroj" st
  | currentRoom st == ServantQuarters && not (hasFlag MaidOutfitWorn st) =
      let (st1, t) = decrementTime 2 st
      in if not (gameActive st1)
           then (st1, t)
           else ( addFlag MaidOutfitWorn st1
                , t ++ [ "Zakladasz stroj pokojowki znaleziony w szafie. Czujesz sie..."
                       , "dziwnie. Ale przynajmniej mozesz udawac, ze tu pracujesz,"
                       , "gdyby ktos cie zobaczyl."
                       ]
                )
  | hasFlag MaidOutfitWorn st = (st, ["Juz masz na sobie stroj pokojowki."])
  | otherwise = (st, ["Nie mozesz tego tutaj zrobic."])

-- Warsztat: pleceniе liny i ostrzenie sztyletu
applySpecialAction "plec_line" st
  | currentRoom st == Workshop && Rope `notElem` inventory st =
      let (st1, t) = decrementTime 4 st
      in if not (gameActive st1)
           then (st1, t)
           else ( addItem Rope st1
                , t ++ [ "Siadasz przy krosnach i konczysz plecenie jednej z lin."
                       , "Po chwili ciezkiej pracy trzymasz w rekach solidna line!"
                       ]
                )
  | Rope `elem` inventory st = (st, ["Masz juz line."])
  | otherwise = (st, ["Nie mozesz tego tutaj zrobic."])

applySpecialAction "naostrz_sztylet" st
  | currentRoom st == Workshop
      && has Dagger st
      && not (hasFlag DaggerSharpened st) =
      let (st1, t) = decrementTime 3 st
      in if not (gameActive st1)
           then (st1, t)
           else ( addFlag DaggerSharpened
                $ addItem SharpDagger
                $ removeItem Dagger st1
                , t ++ [ "Bierzesz sztylet i ostrzysz go na kamieniu szlifierskim."
                       , "Po chwili ostrze jest ostre jak brzytwa."
                       ]
                )
  | hasFlag DaggerSharpened st = (st, ["Sztylet jest juz naostrzony."])
  | otherwise = (st, ["Nie mozesz tego tutaj zrobic."])

-- Sala biesiadna: jedzenie i tron
applySpecialAction "skosztuj_jedzenie" st
  | currentRoom st == DiningHall =
      let (st1, t) = decrementTime 3 st
      in if not (gameActive st1)
           then (st1, t)
           else ( st1
                , t ++ [ "Kosztujesz resztek ze szlacheckiego stolu. Pyszne! Wyszukane"
                       , "dania, jakich nie jadasz na co dzien. Pieczony bazant, tarta"
                       , "z owocami morza, wino... Smakuje pysznie."
                       ]
                )
  | otherwise = (st, ["Nie mozesz tego tutaj zrobic."])

applySpecialAction "usiadz_na_tronie" st
  | currentRoom st == DiningHall =
      let (st1, t) = decrementTime 2 st
      in if not (gameActive st1)
           then (st1, t)
           else ( st1
                , t ++ [ "Siadasz na tronie. Czujesz poczucie dumy - przez chwile jestes"
                       , "ksieciem! Rozgladajac sie z tronu, dostrzegasz pieknie mieniacce"
                       , "sie w swietle swiec zlocone slonce wyrzezbione na suficie."
                       , "Kolejne slonce w tym zamku..."
                       ]
                )
  | otherwise = (st, ["Nie mozesz tego tutaj zrobic."])

-- Dziedziniec: lawka, brama, spacer
applySpecialAction "usiadz_na_lawce" st
  | currentRoom st == Courtyard =
      let (st1, t) = decrementTime 2 st
      in if not (gameActive st1)
           then (st1, t)
           else ( st1
                , t ++ [ "Siadasz na lawce i rozgladasz sie dookola. Ogrod jest przepiekny."
                       , "Na samym jego srodku stoi fontanna, ktorej szczyt zdobi maly kanarek."
                       , "Zdajesz sobie sprawe, ze bardzo lubisz kanarki."
                       ]
                )
  | otherwise = (st, ["Nie mozesz tego tutaj zrobic."])

applySpecialAction "zobacz_brame" st
  | currentRoom st == Courtyard =
      let (st1, t) = decrementTime 2 st
          extra = if hasFlag GateOpen st1
                    then "Brama jest obecnie otwarta."
                    else "Brama jest zamknieta na klucz."
      in if not (gameActive st1)
           then (st1, t)
           else ( st1
                , t ++ [ "Wejscia strzeze potezna brama zamknieta na klucz. Wysokie zlote prety"
                       , "chronia dostepu do czesci, w ktorej ty juz i tak jestes. Na wysokosci"
                       , "twoich oczu widzisz zdobienia, ktore przedstawiaja herb ksiecia,"
                       , "to jest zlote slonce."
                       , extra
                       ]
                )
  | otherwise = (st, ["Nie mozesz tego tutaj zrobic."])

applySpecialAction "spacer_po_ogrodach" st
  | currentRoom st == Courtyard && not (has DogToy st) =
      let (st1, t) = decrementTime 3 st
      in if not (gameActive st1)
           then (st1, t)
           else ( addItem DogToy st1
                , t ++ [ "Przechadzasz sie po ogrodach, gdy nagle twoja uwage przykuwa"
                       , "zabawka dla psow lezaca gdzies w krzakach. Jest to pluszowy bobr,"
                       , "ktory ewidentnie byl wielokrotnie uzywany przez psy lub inne"
                       , "zwierzeta. Zabierasz go - moze sie przyda."
                       ]
                )
  | currentRoom st == Courtyard && has DogToy st =
      let (st1, t) = decrementTime 3 st
      in if not (gameActive st1)
           then (st1, t)
           else (st1, t ++ [ "Przechadzasz sie po ogrodach. Jest pieknie, ale nie znajdujesz"
                           , "juz nic ciekawego."
                           ])
  | otherwise = (st, ["Nie mozesz tego tutaj zrobic."])

-- Sala balowa: rozmowa z ksiezniczka
applySpecialAction "porozmawiaj" st
  | currentRoom st == Ballroom =
      let (st1, t) = decrementTime 5 st
      in if not (gameActive st1)
           then (st1, t)
           else let (st2, msg) = startConversation st1
                in (st2, t ++ msg)
  | otherwise = (st, ["Nie ma tu nikogo, z kim moglbys porozmawiac."])

-- Salon: ksiazki
applySpecialAction "wysun_czerwona" st
  | currentRoom st == Salon =
      let (st1, t) = decrementTime 1 st
      in if not (gameActive st1)
           then (st1, t)
           else ( st1
                , t ++ [ "Wysuwasz czerwona ksiazke... Za nia znajduje sie jedynie tyl szafy."
                       , "Nic ciekawego."
                       ]
                )
  | otherwise = (st, ["Nie mozesz tego tutaj zrobic."])

applySpecialAction "wysun_niebieska" st
  | currentRoom st == Salon && not (has WhiskeyBottle st) =
      let (st1, t) = decrementTime 1 st
      in if not (gameActive st1)
           then (st1, t)
           else ( addItem WhiskeyBottle st1
                , t ++ [ "Wysuwasz niebieska ksiazke... Za nia schowana jest butelka dosc"
                       , "drogiego trunku - whiskey! Co prawda jest ona jedynie do polowy"
                       , "pelna, ale zabierasz ja."
                       ]
                )
  | currentRoom st == Salon && has WhiskeyBottle st =
      let (st1, t) = decrementTime 1 st
      in if not (gameActive st1)
           then (st1, t)
           else (st1, t ++ ["Za niebieska ksiazka jest puste miejsce - juz zabrales whiskey."])
  | otherwise = (st, ["Nie mozesz tego tutaj zrobic."])

-- Biuro ksiecia: czytanie ksiazki (pulapka czasowa)
applySpecialAction "czytaj_ksiazke" st
  | currentRoom st == DukeOffice =
      let (st1, t) = decrementTime 20 st
      in if not (gameActive st1)
           then (st1, [ "Jedna z ksiazek na biurku ksiecia nosi tytul \"Learn You a Haskell for Great Good!\""
                      , "Zanurzasz sie w lekturze. Jest to doprawdy interesujaca ksiazka."
                      , "Jej lektura tak cie wciagnela, ze spedziles nad nia naprawde"
                      , "DUZO czasu..."
                      ] ++ t)
           else (st1, [ "Jedna z ksiazek na biurku ksiecia nosi tytul \"Learn You a Haskell for Great Good!\""
                      , "Zanurzasz sie w lekturze. Jest to doprawdy interesujaca ksiazka."
                      , "Jej lektura tak cie wciagnela, ze spedziles nad nia naprawde"
                      , "DUZO czasu..."
                      ] ++ t)
  | otherwise = (st, ["Nie mozesz tego tutaj zrobic."])

-- Sypialnia ksiecia: zmierz sie i tajne przejscie
applySpecialAction "zmierz_sie" st
  | currentRoom st == DukeBedroom && not (hasFlag DukeAsleep st) =
      ( gameOver st
      , [ ""
        , horizontalLine
        , "Wychodzisz z cienia i stajesz naprzeciw ksiecia."
        , "\"A wiec mamy intruza!\" - ryczy ksiaze, unoszac miecz."
        , "Zanim zdazysz mrugnac, ksiaze wykonuje perfekcyjne ciecie."
        , "Ostatnie co widzisz, to blask stali i podloge zblizajaca sie"
        , "do twoich oczu..."
        , horizontalLine
        , "Ksiaze bez problemu dekapituje bohatera. Koniec gry."
        ]
      )
  | currentRoom st == DukeBedroom && hasFlag DukeAsleep st =
      (st, ["Ksiaze spi twardo. Nie ma z kim walczyc."])
  | otherwise = (st, ["Nie mozesz tego tutaj zrobic."])

applySpecialAction "uzyj_przejscia" st
  | currentRoom st == DukeBedroom
      && hasFlag SecretPassageFound st
      && has CrystalBall st = winningSecretPassage st
  | currentRoom st == DukeBedroom
      && hasFlag SecretPassageFound st =
      (st, [ "Zagladasz w ciemny otwor przejscia... i cofasz sie."
           , "Nie po to ryzykowales glowe, zeby uciec z pustymi rekami."
           , "Najpierw znajdz krysztalowa kule. Zlecenia sie nie porzuca."
           ])
  | otherwise = (st, ["Nie ma tu zadnego tajnego przejscia. A przynajmniej jeszcze go nie znalazles."])

-- Kwatery rodziny: kolysanka
applySpecialAction "kolysanka" st
  | currentRoom st == FamilyQuarters
      && hasFlag DogsCalmed st
      && Set.member FamilyQuarters (searchedRooms st) =
      let (st1, t) = decrementTime 3 st
      in if not (gameActive st1)
           then (st1, t)
           else ( st1
                , t ++ [ "Spiewasz cicha kolysanke spiacym dzieciom ksiecia."
                       , "Wydaje sie, ze usmiechaja sie przez sen. Milutkie."
                       , "Niestety straciles troche czasu."
                       ]
                )
  | otherwise = (st, ["Nie mozesz tego tutaj zrobic."])

-- Astrolabium: badanie planet (wszystkie zwracaja tylko komunikaty oprocz Slonca i Ksiezyca) ***
applySpecialAction k st
  | currentRoom st == Astrolabe
      && k `elem` [ "zbadaj_merkurego", "zbadaj_wenus", "zbadaj_ziemie"
                  , "zbadaj_marsa", "zbadaj_jowisza", "zbadaj_saturna"
                  , "zbadaj_urana", "zbadaj_neptuna" ] =
      let (st1, t) = decrementTime 2 st
      in if not (gameActive st1)
           then (st1, t)
           else ( st1
                , t ++ [ "Po dokladnej analizie dochodzisz do wniosku, ze jest to jedynie"
                       , "duza metalowa kula."
                       ]
                )

applySpecialAction "zbadaj_ksiezyc" st
  | currentRoom st == Astrolabe =
      ( gameOver st
      , [ ""
        , horizontalLine
        , "Podczas inspekcji ksiezyc urywa sie ze statywu i spadajac powoduje"
        , "pekniecie w podlodze. Obserwujesz jedynie jak poczatkowa szczelina"
        , "rozrasta sie na caly pokoj. Nastepnie podloga zalamuje sie i spadasz"
        , "w dol. Upadek jest dla ciebie zabojczy."
        , horizontalLine
        , "Zginales po upadku z astrolabium."
        ]
      )
  | otherwise = (st, ["Nie mozesz tego tutaj zrobic."])

applySpecialAction "zbadaj_slonce" st
  | currentRoom st == Astrolabe && hasFlag CrystalBallTaken st =
      let (st1, t) = decrementTime 2 st
      in if not (gameActive st1)
           then (st1, t)
           else (st1, t ++ ["Schowek w sloncu jest juz pusty - zabrales krysztalowa kule."])
  | currentRoom st == Astrolabe =
      let (st1, t) = decrementTime 2 st
      in if not (gameActive st1)
           then (st1, t)
           else ( addFlag CrystalBallTaken $ addItem CrystalBall st1
                , t ++ [ "Obmacujesz slonce i zdajesz sobie sprawe, ze nie jest ono idealnie"
                       , "gladka kula, lecz posiada na sobie dwa przyciski. Kiedy je klikasz,"
                       , "otwiera sie schowek, w ktorym znajduje sie ona - krysztalowa kula!"
                       , ""
                       , "*** ZNALAZLES KRYSZTALOWA KULE! ***"
                       , ""
                       , "Blyszczaca sfera mniej wiecej wielkosci zacisniecej piesci mieni sie"
                       , "w swietle ksiezyca tysiacem barw. Znalazles wreszcie obiekt swoich"
                       , "poszukiwan. Teraz jedyne co pozostalo to wydostanie sie z zamku!"
                       ]
                )
  | otherwise = (st, ["Nie mozesz tego tutaj zrobic."])

-- Domyslnie: nieznana akcja
applySpecialAction key st = (st, ["Nieznana akcja: '" ++ key ++ "'. Wpisz 'instrukcje' lub 'rozejrzyj' aby zobaczyc dostepne polecenia."])

-- Zakonczenie - wygrane

-- Wygrana przez wyjscie oknem na szczycie wiezy.
winningWindow :: GameState -> (GameState, [String])
winningWindow st =
  ( winning st
  , [ ""
    , horizontalLine
    , "*****************************************************"
    , "*                   WYGRANA!                        *"
    , "*****************************************************"
    , horizontalLine
    , ""
    , "Wychodzisz przez okno, tym samym ktorym wszedles. Z krysztalowa"
    , "kula bezpiecznie schowana pod plaszczem, zeskakujesz na dach"
    , "sasiedniej budowli i wymykasz sie w ciemnosc nocy."
    , ""
    , "Reginald znika w mroku uliczek Averheim, a krysztalowa kula"
    , "mieni sie delikatnie w swietle ostatnich gwiazd."
    , "Zlecenie wykonane. Czeka cie sowita nagroda."
    , ""
    , "Pozostaly czas: " ++ show (timeLeft st) ++ " minut."
    , ""
    , "Gratulacje! Ukonczyles gre \"Krysztalowa Kula\"!"
    , horizontalLine
    ]
  )

-- Wygrana przez tajne przejscie w sypialni ksiecia.
winningSecretPassage :: GameState -> (GameState, [String])
winningSecretPassage st =
  ( winning st
  , [ ""
    , horizontalLine
    , "*****************************************************"
    , "*                   WYGRANA!                        *"
    , "*****************************************************"
    , horizontalLine
    , ""
    , "Wsuwasz sie w ciemny otwor tajnego przejscia. Waski korytarz"
    , "wiedzie kreta droga przez grubosc murow, az w koncu uderza cie"
    , "w twarz zimne nocne powietrze. Wychodzisz za murem zamku,"
    , "wprost w cien przybramnych zarosli."
    , ""
    , "Reginald prostuje sie, poprawia plaszcz i bez pospiechu odchodzi"
    , "w mrok Averheim. Krysztalowa kula mieni sie delikatnie pod tkanina."
    , "Nikt go nie widzial. Nikt nigdy sie nie dowie."
    , "Zlecenie wykonane. Czeka cie sowita nagroda."
    , ""
    , "Pozostaly czas: " ++ show (timeLeft st) ++ " minut."
    , ""
    , "Gratulacje! Ukonczyles gre \"Krysztalowa Kula\"!"
    , horizontalLine
    ]
  )
