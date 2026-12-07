-- Modul Types definiuje wszystkie typy danych uzywane w grze
module Types
  ( Room(..)
  , Item(..)
  , Flag(..)
  , Command(..)
  , GameState(..)
  , initialState
  ) where

import Data.Set (Set)
import qualified Data.Set as Set

-- Wszystkie pokoje w zamku
data Room
  = TopOfTower
  | MiddleOfTower
  | BottomOfTower
  | Kitchen
  | GuardQuarters
  | ServantQuarters
  | Workshop
  | DiningHall
  | Courtyard
  | Ballroom
  | Salon
  | ThroneRoom
  | StewardOffice
  | DukeOffice
  | FamilyQuarters
  | DukeBedroom
  | Astrolabe
  | CastleExit
  deriving (Eq, Show, Ord, Enum, Bounded)

-- Wszystkie przedmioty wystepujace w grze
data Item
  = Crowbar
  | Dagger
  | SharpDagger
  | SmokeBomb
  | Candle
  | GnawedBones
  | SmallCoin
  | DogToy
  | Rope
  | Cigar
  | WhiskeyBottle
  | GoldenKey
  | IronKey
  | CrystalBall
  | MaidOutfit
  | SunMedallion
  deriving (Eq, Show, Ord, Enum, Bounded)

-- Flagi (stan swiata)
data Flag
  = TutorialDone           -- Gracz dotarl na parter (rozpoczyna sie liczenie czasu)
  | TrapdoorFound          -- Znaleziono zapadnie w srodku wiezy
  | TrapdoorCleared        -- Odgruzowano zapadnie (przejscie na parter wiezy)
  | LightedMiddleTower     -- Oswietlono srodek wiezy swieczka
  | GuardsAlerted          -- Straze wiedza o intruzie (zamknieta droga przez kwatery)
  | GuardsApproaching      -- Straze wlasnie nadchodza (kuchnia - gracz musi sie ukryc)
  | StewardNeutralized     -- Szambelan zneutralizowany
  | StewardAwoken          -- Szambelan wlasnie sie obudzil
  | DogsCalmed             -- Psy uspokojone (mozna wejsc do sypialni)
  | DukeAsleep             -- Ksiaze spi (mozna wejsc do sypialni i przeszukac)
  | RopeAttached           -- Lina zamocowana w astrolabium
  | GateOpen               -- Brama zamkowa otwarta
  | DaggerSharpened        -- Sztylet naostrzony
  | MaidOutfitWorn         -- Stroj pokojowki zalozony
  | CrystalBallTaken       -- Krysztalowa kula juz zostala zabrana z astrolabium
  | SecretPassageFound     -- Tajne przejscie odkryte w sypialni ksiecia
  | OfficeDoorOpen         -- Drzwi biura ksiecia odblokowane
  | VisitedBottomOfTower   -- Gracz pierwszy raz wszedl na parter wiezy (komunikat)
  deriving (Eq, Show, Ord, Enum, Bounded)

-- Polecenia, ktore moze wydac gracz (Parser zamienia tekst na wartosc tego typu)
data Command
  = Look                       -- Rozejrzyj sie
  | Search                     -- Przeszukaj
  | Inventory                  -- Pokaz ekwipunek
  | TimeCheck                  -- Sprawdz pozostaly czas
  | Help                       -- Wyswietl instrukcje
  | Go Room                    -- Idz do innego pokoju
  | Use Item                   -- Uzyj przedmiotu z ekwipunku
  | Action String              -- Akcja specjalna (np. "wyjdz_oknem", "naostrz_sztylet")
  | Answer Int                 -- Odpowiedz numerowana w dialogu
  | Restart                    -- Zrestartuj gre
  | Quit                       -- Wyjdz z gry (zakoncz program)
  | Empty                      -- Pusty input (uzytkownik wcisnal Enter)
  | Unknown String             -- Nierozpoznane polecenie
  deriving (Eq, Show)

-- Centralny rekord opisujacy stan gry
-- Kazda akcja przyjmuje stan i zwraca nowy stan
data GameState = GameState
  { currentRoom       :: Room          -- Aktualne polozenie gracza
  , inventory         :: [Item]        -- Przedmioty trzymane w ekwipunku
  , timeLeft          :: Int           -- Pozostaly czas (w minutach)
  , searchedRooms     :: Set Room      -- Pokoje juz przeszukane
  , flags             :: Set Flag      -- Aktywne flagi swiata
  , gameActive        :: Bool          -- Czy gra trwa (False po wygranej/przegranej)
  , conversationStage :: Maybe Int     -- Stan dialogu z ksiezniczka (Nothing = brak rozmowy)
  , wantsRestart      :: Bool          -- Czy uzytkownik chce zrestartowac (sygnal dla petli)
  , wantsQuit         :: Bool          -- Czy uzytkownik chce zakonczyc program
  } deriving (Show)

-- Stan poczatkowy nowej gry
-- Na start 4 przedmioty, 120 minut czasu
initialState :: GameState
initialState = GameState
  { currentRoom       = TopOfTower
  , inventory         = [Crowbar, Dagger, SmokeBomb, Candle]
  , timeLeft          = 120
  , searchedRooms     = Set.empty
  , flags             = Set.empty
  , gameActive        = True
  , conversationStage = Nothing
  , wantsRestart      = False
  , wantsQuit         = False
  }
