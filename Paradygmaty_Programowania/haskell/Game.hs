-- Modul Game zawiera funkcje wysokiego poziomu obslugujace pelny przebieg gry:
module Game
  ( welcomeBanner,
    introduction,
    instructions,
    runGame,
    dispatchCommand,
  )
where

import Actions
import Dialog (respondInDialog)
import Parser (parseCommand)
import System.IO (hFlush, hIsEOF, stdin, stdout)
import Types
import World (horizontalLine)

welcomeBanner :: [String]
welcomeBanner =
  [ horizontalLine,
    "  KRYSZTALOWA KULA",
    "  PARP 26L. Maciej Boguslawski, Hubert Kaczynski, Bartosz Zelazko",
    "  (wersja Haskell)",
    horizontalLine
  ]

introduction :: [String]
introduction =
  [ "",
    horizontalLine,
    "   K R Y S Z T A L O W A   K U L A",
    "   ===============================",
    horizontalLine,
    "",
    "Nazywasz sie Reginald, jestes profesjonalnym wlamywaczem i zlodziejem.",
    "Akurat tej ciemnej nocy znajdujesz sie w sercu miasta Averheim.",
    "Tutaj wlasnie miesci sie siedziba ksiecia elektora Mariusza Leitdorfa,",
    "z ktorym zwiazane jest twoje najnowsze zlecenie.",
    "",
    "Masz za zadanie znalezc drogocenny przedmiot, a nastepnie wyniesc go",
    "z zamku ksiecia niezauwazony. Rozchodzi sie o krysztalowa kule -",
    "blyszczaca sfere mniej wiecej wielkosci zacisnietej piesci.",
    "Ksiaze trzyma ja blisko siebie w czesci zamku zarezerwowanej",
    "dla jego prywatnych kwater.",
    "",
    "Wlamujesz sie w srodku nocy, kiedy wiekszosc sluzby i mieszkancow",
    "powinna spac. Niedlugo jednak zapieje pierwszy kogut i misja",
    "skonczy sie niepowodzeniem. Spiesz sie, a czeka cie sowita nagroda.",
    "",
    "Powodzenia...",
    "",
    horizontalLine,
    "Twoj ekwipunek:",
    "  - Lom",
    "  - Sztylet",
    "  - Bomba dymna (jednorazowa)",
    "  - Swieczka",
    horizontalLine
  ]

instructions :: [String]
instructions =
  [ "",
    horizontalLine,
    "INSTRUKCJE GRY - KRYSZTALOWA KULA",
    horizontalLine,
    "",
    "PODSTAWOWE KOMENDY:",
    "  rozejrzyj           - Rozejrzyj sie w pomieszczeniu",
    "  przeszukaj          - Przeszukaj pomieszczenie",
    "  ekwipunek           - Pokaz zawartosc ekwipunku",
    "  czas                - Sprawdz pozostaly czas",
    "  instrukcje          - Wyswietl te instrukcje",
    "  restart             - Rozpocznij gre od nowa",
    "  quit                - Zakoncz program",
    "",
    "PORUSZANIE SIE:",
    "  idz <pokoj>         - Przejdz do sasiedniego pokoju (np. 'idz kuchnia')",
    "                        Mozesz tez wpisac sama nazwe pokoju (np. 'kuchnia')",
    "",
    "PRZEDMIOTY:",
    "  uzyj <przedmiot>    - Uzyj przedmiotu z ekwipunku (0 min)",
    "                        np. 'uzyj sztylet'",
    "",
    "AKCJE DODATKOWE:",
    "  Rozne akcje dostepne w poszczegolnych pokojach.",
    "  Uzyj 'rozejrzyj' aby zobaczyc dostepne opcje.",
    "",
    "DIALOG:",
    "  odpowiedz <numer>   - Odpowiedz w aktywnym dialogu",
    "                        (lub po prostu wpisz numer, np. '2')",
    "",
    "UWAGA: Kazde przejscie i przeszukanie kosztuje czas!",
    "Przedmioty uzywane sa za darmo czasowo. Masz okolo 2 godzin.",
    horizontalLine
  ]

-- | Glowna petla gry. Czyta polecenia od uzytkownika do skutku
runGame :: GameState -> IO ()
runGame st = do
  printAll introduction
  printAll instructions
  let (_, look) = handleLook st
  printAll look
  loop st

loop :: GameState -> IO ()
loop st
  | wantsQuit st = do
      putStrLn "Do widzenia!"
      return ()
  | wantsRestart st = do
      putStrLn ""
      putStrLn "Restart gry..."
      putStrLn ""
      runGame initialState
  | not (gameActive st) = do
      putStrLn ""
      putStrLn horizontalLine
      putStrLn "  Gra zakonczyla sie."
      putStrLn "  Wpisz 'restart' aby zagrac ponownie."
      putStrLn "  Wpisz 'quit' aby zakonczyc program."
      putStrLn horizontalLine
      readPromptThen st
  | otherwise = readPromptThen st

readPromptThen :: GameState -> IO ()
readPromptThen st = do
  putStr "> "
  hFlush stdout
  eof <- hIsEOF stdin
  if eof
    then do
      putStrLn ""
      putStrLn "Koniec strumienia wejscia. Do widzenia!"
    else do
      line <- getLine
      let cmd = parseCommand line
      st' <- dispatchCommand cmd st
      loop st'

dispatchCommand :: Command -> GameState -> IO GameState
dispatchCommand cmd st = case cmd of
  Empty -> return st
  Quit -> return st {wantsQuit = True}
  Restart -> return st {wantsRestart = True}
  Help -> printAll instructions >> return st
  Look -> runHandler st handleLook
  Search -> runHandler st handleSearch
  Inventory -> runHandler st handleInventory
  TimeCheck -> runHandler st handleTimeCheck
  Go room -> runHandler st (handleGo room)
  Use item -> runHandler st (handleUse item)
  Action key -> runHandler st (handleSpecialAction key)
  Answer n -> handleAnswer n st
  Unknown msg -> putStrLn ("? " ++ msg) >> return st

runHandler :: GameState -> (GameState -> (GameState, [String])) -> IO GameState
runHandler st h = do
  let (st', msgs) = h st
  printAll msgs
  return st'

handleAnswer :: Int -> GameState -> IO GameState
handleAnswer n st = case conversationStage st of
  Nothing -> do
    putStrLn "Nie prowadzisz teraz zadnej rozmowy."
    return st
  Just _ -> do
    let (st', msgs, _ended) = respondInDialog n st
    printAll msgs
    return st'

printAll :: [String] -> IO ()
printAll = mapM_ putStrLn
