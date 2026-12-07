-- Modul Parser zamienia surowy tekst wpisany przez gracza
-- na wartosci typu 'Command' z modulu Types.
module Parser
  ( parseCommand,
  )
where

import Data.Char (isDigit, toLower)
import Types
import World (parseItem, parseRoom)

parseCommand :: String -> Command
parseCommand raw =
  let stripped = stripDot (trim raw)
      lowered = map toLower stripped
      tokens = words lowered
   in case tokens of
        [] -> Empty
        [t]
          | t `elem` ["rozejrzyj", "rozejrzyj_sie", "look", "l"] -> Look
          | t `elem` ["przeszukaj", "search"] -> Search
          | t `elem` ["ekwipunek", "inventory", "i", "inv"] -> Inventory
          | t `elem` ["czas", "time"] -> TimeCheck
          | t `elem` ["instrukcje", "pomoc", "help", "h", "?"] -> Help
          | t `elem` ["restart", "start", "od_nowa", "nowa_gra"] -> Restart
          | t `elem` ["wyjdz", "quit", "exit", "q", "koniec"] -> Quit
          | all isDigit t && not (null t) -> Answer (read t)
          | otherwise -> tryRoomOrAction t [] raw
        (cmd : rest)
          | cmd `elem` ["idz", "go", "przejdz"] -> tryGo rest
          | cmd `elem` ["uzyj", "use"] -> tryUse rest
          | cmd `elem` ["odpowiedz", "odp", "answer"] -> tryAnswer rest
          | otherwise -> tryRoomOrAction cmd rest raw

tryGo :: [String] -> Command
tryGo [] = Unknown "Brak celu dla polecenia 'idz'."
tryGo ws = case parseRoom (joinUnderscore ws) of
  Just r -> Go r
  Nothing -> Unknown ("Nieznany pokoj: " ++ unwords ws)

tryUse :: [String] -> Command
tryUse [] = Unknown "Brak celu dla polecenia 'uzyj'."
tryUse ws = case parseItem (joinUnderscore ws) of
  Just it -> Use it
  Nothing -> Unknown ("Nieznany przedmiot: " ++ unwords ws)

tryAnswer :: [String] -> Command
tryAnswer [] = Unknown "Brak numeru odpowiedzi."
tryAnswer (w : _)
  | all isDigit w && not (null w) = Answer (read w)
  | otherwise = Unknown ("Nieprawidlowy numer odpowiedzi: " ++ w)

tryRoomOrAction :: String -> [String] -> String -> Command
tryRoomOrAction t rest _ =
  let joined = joinUnderscore (t : rest)
   in case parseRoom joined of
        Just r -> Go r
        Nothing -> Action joined

joinUnderscore :: [String] -> String
joinUnderscore = foldr1 (\a b -> a ++ "_" ++ b)

trim :: String -> String
trim = f . f where f = reverse . dropWhile (`elem` (" \t\n\r" :: String))

stripDot :: String -> String
stripDot s
  | not (null s) && last s == '.' = init s
  | otherwise = s
