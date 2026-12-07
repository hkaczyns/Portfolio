-- Modul Main: punkt wejscia do programu.
module Main where

import Game (runGame, welcomeBanner)
import Types (initialState)

main :: IO ()
main = do
  mapM_ putStrLn welcomeBanner
  runGame initialState
