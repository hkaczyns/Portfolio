-- Modul Dialog obsluguje rozmowe z ksiezniczka Aleksandra w sali balowej.
module Dialog
  ( startConversation,
    showCurrentDialogPrompt,
    respondInDialog,
  )
where

import Types

startConversation :: GameState -> (GameState, [String])
startConversation st =
  let st' = st {conversationStage = Just 0}
      msg =
        [ "Podchodzisz do placzacej kobiety...",
          ""
        ]
          ++ dialogPrompt 0
   in (st', msg)

showCurrentDialogPrompt :: GameState -> [String]
showCurrentDialogPrompt st = case conversationStage st of
  Just s -> dialogPrompt s
  Nothing -> ["Nie prowadzisz teraz zadnej rozmowy."]

dialogPrompt :: Int -> [String]
dialogPrompt 0 =
  [ "Widzisz przed soba mloda kobiete w eleganckiej sukni balowej.",
    "Ma zaczerwienione od placzu oczy i rozmazany tusz na policzkach.",
    "Siedzi skulona na schodkach estrady, nie zauwazajac cie.",
    "",
    "Wybierz opcje dialogowa:",
    "  odpowiedz 1. - \"Wszystko w porzadku? Czemu placzesz?\"",
    "  odpowiedz 2. - \"Dobry wieczor. Nie spodziewalem sie tu nikogo.\"",
    "  odpowiedz 3. - \"Przepraszam, ze przeszkadzam...\""
  ]
dialogPrompt 1 =
  [ "\"Wiesz, dzisiejszy bal mial byc najwazniejszym wydarzeniem sezonu.",
    "Przyjechala cala okoliczna szlachta, orkiestra grala do bialego rana...",
    "A ja spedzilam caly wieczor pod sciana, bo nikt - absolutnie nikt -",
    "nie chcial ze mna zatanczyc. Wszyscy maja mojego ojca za szalenca,",
    "a ja jestem dla nich corka szalenca. Wiec trzymaja sie z daleka,",
    "jakby szalenstwo bylo zarazliwe.\"",
    "",
    "Wybierz opcje:",
    "  odpowiedz 1. - \"Dlaczego uwazaja twojego ojca za szalenca?\"",
    "  odpowiedz 2. - \"To rzeczywiscie paskudna sytuacja...\"",
    "  odpowiedz 3. - \"W takim razie - moge prosic do tanca?\""
  ]
dialogPrompt 3 =
  [ "\"Naprawde? Chcesz ze mna zatanczyc?\"",
    "Jej oczy rozjasniaja sie po raz pierwszy tego wieczoru.",
    "\"To... to byloby cudowne! A jaki taniec proponujesz?\"",
    "",
    "Wybierz taniec:",
    "  odpowiedz 1. - Carolle",
    "  odpowiedz 2. - Walca",
    "  odpowiedz 3. - Pavane",
    "  odpowiedz 4. - Saltarello"
  ]
dialogPrompt 4 =
  [ "Zaczynacie tanczyc. Wasze kroki odbijaja sie echem w pustej sali.",
    "Aleksandra usmiecha sie - pierwszy raz tego wieczoru naprawde",
    "szczerze. Przez okna wpada blask ksiezyca, oswietlajac parkiet.",
    "",
    "Wybierz temat rozmowy:",
    "  odpowiedz 1. - \"Piekna suknia. Pasuje do ciebie.\"",
    "  odpowiedz 2. - \"Swietnie tanczysz.\"",
    "  odpowiedz 3. - \"Cicha noc dzisiaj, prawda?\""
  ]
dialogPrompt _ = []

respondInDialog :: Int -> GameState -> (GameState, [String], Bool)
respondInDialog choice st = case (conversationStage st, choice) of
  (Just 0, 1) ->
    endDialog
      st
      [ "",
        "Kobieta podnosi na ciebie zalzawione oczy.",
        "\"Prosze, zostaw mnie. Nie chce wspolczucia od obcych.\"",
        "Odwraca sie plecami. Wyraznie nie ma ochoty na rozmowe.",
        "",
        "[Rozmowa sie zakonczyla]"
      ]
  (Just 0, 2) ->
    let st' = st {conversationStage = Just 1}
        msg =
          [ "",
            "\"Ja... ja tez sie nie spodziewalam, ze tu jeszcze bede o tej porze.",
            "Goscie dawno sie rozjechali, a ja zostalam, bo... coz, nikt nie",
            "raczyl ze mna zatanczyc chocby jednego tanca. Na dodatek kon,",
            "na ktorym przyjechalam, wystraszyl sie psow ojca i uciekl.\"",
            "",
            "\"Jestem Aleksandra, corka ksiecia Leitdorfa, pana tego zamku.",
            "A ty? Zreszta, niewazne. I tak milo, ze ktos w ogole ze mna",
            "rozmawia.\"",
            ""
          ]
            ++ dialogPrompt 1
     in (st', msg, False)
  (Just 0, 3) ->
    let st' = st {conversationStage = Just 1}
        msg =
          [ "",
            "Kobieta ociera lzy i prostuje sie z godnoscia.",
            "\"Nie, nie przeszkadzasz. Wlasciwie to milo spotkac kogos,",
            "kto nie ucieka na moj widok. Jestem Aleksandra.\"",
            ""
          ]
            ++ dialogPrompt 1
     in (st', msg, False)
  (Just 1, 1) ->
    endDialog
      st
      [ "",
        "Twarz Aleksandry tezeje.",
        "\"Wiesz co? Nie chce o nim gadac. Im wiecej o tym mowie,",
        "tym bardziej sie nakrecam. Wybacz, ale chyba chce juz",
        "po prostu zostac sama.\"",
        "",
        "[Rozmowa sie zakonczyla]"
      ]
  (Just 1, 2) ->
    let msg =
          [ "",
            "\"Paskudna to malo powiedziane.\" Aleksandra kreci glowa z gorycza.",
            "",
            "\"Moj ojciec... on kiedys byl normalnym wladca. Ale odkad zdobyl",
            "te swoja krysztalowa kule, kompletnie mu odbilo. Zamknal sie",
            "w astrolabium na szczycie zamku i dniami gapi sie w te sfere,",
            "mamroczac cos o ukrytej mocy slonca i sekretach wszechswiata.",
            "Na balu, zamiast rozmawiac o polityce jak przystoi szlachcicowi,",
            "znow zaczal prawic kazania o tej kuli. Goscie pili, smiali sie",
            "za jego plecami... az w koncu ktos nie wytrzymal i mu to powiedzial.",
            "Ojciec wpadl w szal - pewnie teraz albo cwiczy fechtunek na kukle,",
            "zeby sie rozladowac, albo zapil zlosc whiskey i spi tak twardo,",
            "ze nawet jego psy by go nie obudzily.\"",
            ""
          ]
            ++ dialogPrompt 1
     in (st, msg, False)
  (Just 1, 3) ->
    let st' = st {conversationStage = Just 3}
        msg = "" : dialogPrompt 3
     in (st', msg, False)
  (Just 3, 1) ->
    let msg =
          [ "",
            "\"Carolle? We dwojke? To taniec grupowy, wygladalibysmy",
            "dosc absurdalnie. Moze cos innego?\"",
            ""
          ]
            ++ dialogPrompt 3
     in (st, msg, False)
  (Just 3, 2) ->
    let st' = st {conversationStage = Just 4}
        msg =
          [ "",
            "Aleksandra z wdziekiem podaje ci dlon.",
            "Zaczynacie krecic sie w walcu po pustym parkiecie...",
            ""
          ]
            ++ dialogPrompt 4
     in (st', msg, False)
  (Just 3, 3) ->
    let st' = st {conversationStage = Just 4}
        msg =
          [ "",
            "Aleksandra dyga z gracja i podaje ci reke.",
            "Zaczynacie tanczyc pavane - powoli, dostojnie, po pustej sali...",
            ""
          ]
            ++ dialogPrompt 4
     in (st', msg, False)
  (Just 3, 4) ->
    endDialog
      st
      [ "",
        "\"Saltarello?!\" Aleksandra patrzy na ciebie z niedowierzaniem.",
        "\"To wiejski skoczek, nie taniec dla dworu! Chyba jednak",
        "nie jestes stad...\"",
        "Obrazona Aleksandra odwraca sie i odchodzi w glab sali.",
        "",
        "[Rozmowa sie zakonczyla]"
      ]
  (Just 4, 1) ->
    endDialog
      st
      [ "",
        "\"Dziekuje.\" Aleksandra usmiecha sie z nuta smutku.",
        "\"Dostalam ja od matki. Mialam do niej pasujacy naszyjnik",
        "z herbem naszego rodu - wiesz, zlote slonce na blekitnym tle.",
        "Gdzies go zgubilam i strasznie zaluje. Byl misternie wykonany,",
        "takie male sloneczko... Chyba wlasnie od tego herbu moj ojciec",
        "ma te swoja obsesje na punkcie slonca.\"",
        "",
        "Tanczycie razem jeszcze przez dluzsza chwile...",
        "[Rozmowa sie zakonczyla]"
      ]
  (Just 4, 2) ->
    endDialog
      st
      [ "",
        "\"Naprawde? Dziekuje. Tanca uczono mnie od malego - chyba jedyne,",
        "w czym corka ksiecia mogla sie wykazac. To i szydelkowanie.\"",
        "Smieje sie cicho i krecicie sie dalej po parkiecie.",
        "",
        "Tanczycie razem jeszcze przez dluzsza chwile...",
        "[Rozmowa sie zakonczyla]"
      ]
  (Just 4, 3) ->
    endDialog
      st
      [ "",
        "\"Prawda?\" Aleksandra rozglada sie po sali z zamysleniem.",
        "\"Dziwnie cicho jak na te pore. Zwykle psy ojca ujadaja na cale",
        "gardlo az do switu. A dzis nawet one odpuscily. Tylko ten",
        "blask ksiezyca i my dwoje na parkiecie. Chyba najpiekniejszy",
        "moment tego okropnego wieczoru.\"",
        "",
        "Tanczycie razem jeszcze przez dluzsza chwile...",
        "[Rozmowa sie zakonczyla]"
      ]
  (Just _, _) -> (st, ["Nieprawidlowa opcja. Sprobuj ponownie."], False)
  (Nothing, _) -> (st, ["Nie prowadzisz teraz zadnej rozmowy."], False)

endDialog :: GameState -> [String] -> (GameState, [String], Bool)
endDialog st msg = (st {conversationStage = Nothing}, msg, True)
