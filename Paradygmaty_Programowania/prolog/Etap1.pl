/* PARP 26L. KRYSZTALOWA KULA. Maciej Boguslawski, Hubert Kaczynski, Bartosz Zelazko */

/* DEKLARACJE */

:- dynamic i_am_at/1, holding/1, czas_pozostaly/1.
:- dynamic przeszukano/1, oswietlone/1.
:- dynamic zapadnia_znaleziona/0, zapadnia_odgruzowana/0.
:- dynamic straze_zaalarmowane/0, straze_nadchodza/0.
:- dynamic szambelan_zneutralizowany/0, szambelan_obudzony/0.
:- dynamic psy_uspokojone/0, ksiaze_spi/0.
:- dynamic lina_zamocowana/0, brama_otwarta/0.
:- dynamic noz_naostrzony/0, stroj_pokojowki/0.
:- dynamic gra_aktywna/0, rozmowa_aktywna/0, rozmowa_stan/1.
:- dynamic kula_znaleziona/0, wydarzenie/1.
:- dynamic tajne_przejscie_odkryte/0.
:- dynamic tutorial_ukonczony/0.

/* CZYSZCZENIE STANU */

:- retractall(i_am_at(_)), retractall(holding(_)), retractall(czas_pozostaly(_)).
:- retractall(przeszukano(_)), retractall(oswietlone(_)).
:- retractall(zapadnia_znaleziona), retractall(zapadnia_odgruzowana).
:- retractall(straze_zaalarmowane), retractall(straze_nadchodza).
:- retractall(szambelan_zneutralizowany), retractall(szambelan_obudzony).
:- retractall(psy_uspokojone), retractall(ksiaze_spi).
:- retractall(lina_zamocowana), retractall(brama_otwarta).
:- retractall(noz_naostrzony), retractall(stroj_pokojowki).
:- retractall(gra_aktywna), retractall(rozmowa_aktywna), retractall(rozmowa_stan(_)).
:- retractall(kula_znaleziona), retractall(wydarzenie(_)).
:- retractall(tajne_przejscie_odkryte).
:- retractall(tutorial_ukonczony).

/* STALE */

czas_na_przejscie(3).
czas_na_przeszukanie(4).
czas_startowy(120).

/* INICJALIZACJA */

inicjalizuj :-
    retractall(i_am_at(_)), retractall(holding(_)), retractall(czas_pozostaly(_)),
    retractall(przeszukano(_)), retractall(oswietlone(_)),
    retractall(zapadnia_znaleziona), retractall(zapadnia_odgruzowana),
    retractall(straze_zaalarmowane), retractall(straze_nadchodza),
    retractall(szambelan_zneutralizowany), retractall(szambelan_obudzony),
    retractall(psy_uspokojone), retractall(ksiaze_spi),
    retractall(lina_zamocowana), retractall(brama_otwarta),
    retractall(noz_naostrzony), retractall(stroj_pokojowki),
    retractall(gra_aktywna), retractall(rozmowa_aktywna), retractall(rozmowa_stan(_)),
    retractall(kula_znaleziona), retractall(wydarzenie(_)),
    retractall(tajne_przejscie_odkryte),
    retractall(tutorial_ukonczony),
    assert(i_am_at(szczyt_wiezy)),
    assert(holding(lom)),
    assert(holding(sztylet)),
    assert(holding(bomba_dymna)),
    assert(holding(swieczka)),
    czas_startowy(T),
    assert(czas_pozostaly(T)),
    assert(gra_aktywna).

/* MECHANIKA CZASU */

/* Odejmij czas i sprawdz czy nie minal */
odejmij_czas(_) :-
    \+ tutorial_ukonczony, !.  % jesli tutorial nieskonczony, nic nie rob

odejmij_czas(Ile) :-
    tutorial_ukonczony,
    czas_pozostaly(T),
    T2 is T - Ile,
    retractall(czas_pozostaly(_)),
    assertz(czas_pozostaly(T2)),
    ( T2 =< 0 ->
        nl, linia,
        write('Slyszysz przejmujacy piew koguta! Zamek zaczyna sie budzic.'), nl,
        write('Sluzba wstaje, straze patroluja korytarze. Nie masz juz dokad uciec.'), nl,
        write('Twoja misja zakonczyla sie niepowodzeniem.'), nl,
        linia, nl,
        koniec_gry
    ;
        true
    ).

pokaz_czas :-
    ( tutorial_ukonczony ->
        czas_pozostaly(T),
        write('  [Pozostaly czas: '), write(T), write(' min]'), nl
    ;
        true
    ).

/* SCIEZKI (POLACZENIA MIEDZY POKOJAMI) */

/* szczyt_wiezy */
sciezka(szczyt_wiezy, srodek_wiezy) :- !.

/* srodek_wiezy */
sciezka(srodek_wiezy, szczyt_wiezy) :- !.
sciezka(srodek_wiezy, parter_wiezy) :-
    zapadnia_odgruzowana, !.
sciezka(srodek_wiezy, parter_wiezy) :-
    write('Nie mozesz sie stad dostac na dol. Przejscie jest zablokowane.'), nl, fail.

/* parter_wiezy */
sciezka(parter_wiezy, kuchnia) :- !.
sciezka(parter_wiezy, srodek_wiezy) :- !.

/* kuchnia */
sciezka(kuchnia, parter_wiezy) :- !.
sciezka(kuchnia, kwatery_sluzby) :- !.
sciezka(kuchnia, sala_biesiadna) :- !.
sciezka(kuchnia, kwatery_strazy) :-
    straze_zaalarmowane,
    write('Po ostatnim incydencie ze straznikami nie odwazysz sie tam wchodzic.'), nl, fail.
sciezka(kuchnia, kwatery_strazy) :- !.

/* kwatery_strazy - nie ma normalnych przejsc, automatyczna ucieczka */

/* kwatery_sluzby */
sciezka(kwatery_sluzby, kuchnia) :- !.
sciezka(kwatery_sluzby, dziedziniec) :- !.
sciezka(kwatery_sluzby, warsztat) :- !.

/* warsztat */
sciezka(warsztat, kwatery_sluzby) :- !.

/* sala_biesiadna */
sciezka(sala_biesiadna, dziedziniec) :- !.
sciezka(sala_biesiadna, biuro_szambelana) :- !.
sciezka(sala_biesiadna, sala_balowa) :- !.
sciezka(sala_biesiadna, kuchnia) :- !.

/* dziedziniec */
sciezka(dziedziniec, sala_biesiadna) :- !.
sciezka(dziedziniec, kwatery_sluzby) :- !.
sciezka(dziedziniec, wyjscie_z_zamku) :-
    brama_otwarta,
    holding(krysztalowa_kula), !.
sciezka(dziedziniec, wyjscie_z_zamku) :-
    brama_otwarta,
    \+ holding(krysztalowa_kula),
    write('Mozesz wyjsc, ale nie masz jeszcze krysztalowej kuli!'), nl,
    write('Nie mozesz wrocic z pustymi rekami.'), nl, fail.
sciezka(dziedziniec, wyjscie_z_zamku) :-
    \+ brama_otwarta,
    write('Brama jest zamknieta na klucz. Potrzebujesz kluczy do bramy.'), nl, fail.

/* sala_balowa */
sciezka(sala_balowa, sala_biesiadna) :- !.
sciezka(sala_balowa, salon) :- !.

/* salon */
sciezka(salon, sala_balowa) :- !.
sciezka(salon, sala_tronowa) :- !.
sciezka(salon, biuro_ksiecia) :-
    wydarzenie(drzwi_biura_otwarte), !.
sciezka(salon, biuro_ksiecia) :-
    \+ wydarzenie(drzwi_biura_otwarte),
    write('Drzwi do biura ksiecia sa zamkniete na klucz.'), nl, fail.

/* sala_tronowa */
sciezka(sala_tronowa, salon) :- !.

/* biuro_szambelana */
sciezka(biuro_szambelana, sala_biesiadna) :- !.
sciezka(biuro_szambelana, kwatery_rodziny) :- !.

/* biuro_ksiecia */
sciezka(biuro_ksiecia, salon) :- !.
sciezka(biuro_ksiecia, sypialnia_ksiecia) :- !.

/* kwatery_rodziny */
sciezka(kwatery_rodziny, biuro_szambelana) :- !.
sciezka(kwatery_rodziny, sypialnia_ksiecia) :-
    psy_uspokojone, !.
sciezka(kwatery_rodziny, sypialnia_ksiecia) :-
    \+ psy_uspokojone,
    write('Psy blokuja przejscie do sypialni ksiecia. Musisz je jakos uspokojc.'), nl, fail.

/* sypialnia_ksiecia */
sciezka(sypialnia_ksiecia, kwatery_rodziny) :- !.
sciezka(sypialnia_ksiecia, biuro_ksiecia) :- !.
sciezka(sypialnia_ksiecia, astrolabium) :- !.

/* astrolabium */
sciezka(astrolabium, sypialnia_ksiecia) :- !.
sciezka(astrolabium, wyjscie_z_zamku) :-
    lina_zamocowana,
    holding(krysztalowa_kula), !.
sciezka(astrolabium, wyjscie_z_zamku) :-
    lina_zamocowana,
    \+ holding(krysztalowa_kula),
    write('Mozesz zjechac po linie, ale nie masz krysztalowej kuli!'), nl, fail.
sciezka(astrolabium, wyjscie_z_zamku) :-
    \+ lina_zamocowana,
    write('Okno jest zbyt wysoko. Potrzebujesz liny zeby sie spuscic.'), nl, fail.

/* RUCH */

idz(_) :-
    \+ gra_aktywna,
    write('Gra sie zakonczyla. Wpisz "start." aby zaczac od nowa.'), nl, !.

idz(_) :-
    straze_nadchodza,
    write('Straze nadchodza! Nie masz czasu na ucieczke! Musisz sie ukryc!'), nl,
    write('Dostepne akcje: ukryj_w_kotle. / ukryj_pod_stolem. / ukryj_w_piecu.'), nl,
    write('Lub uzyj: uzyj(bomba_dymna).'), nl, !.

idz(_) :-
    szambelan_obudzony,
    write('Szambelan na ciebie patrzy! Musisz zareagowac!'), nl,
    write('Uzyj przedmiotu: uzyj(sztylet). / uzyj(bomba_dymna). / uzyj(lina).'), nl, !.

idz(Dokad) :-
    gra_aktywna,
    i_am_at(Tutaj),
    ( once(sciezka(Tutaj, Dokad)) ->
        retract(i_am_at(Tutaj)),
        assert(i_am_at(Dokad)),
        czas_na_przejscie(T),
        odejmij_czas(T),
        gra_aktywna,  % sprawdz czy czas nie minal
        !,
        wejdz_do_pokoju
    ;
        write('Nie mozesz stad przejsc do '), write(Dokad), write('.'), nl
    ).

idz(_) :- !.

/* Obsluga zdarzen specjalnych przy wejsciu do pokoju */
wejdz_do_pokoju :-
    i_am_at(kwatery_strazy), !,
    zdarzenie_kwatery_strazy.

wejdz_do_pokoju :-
    i_am_at(wyjscie_z_zamku), !,
    wygrana.

wejdz_do_pokoju :-
    i_am_at(parter_wiezy),
    \+ wydarzenie(odwiedzono_parter),
    !,
    assert(wydarzenie(odwiedzono_parter)),
    assert(tutorial_ukonczony),
    rozejrzyj_sie,
    nl,
    write('** Zerkniecie na zegarek mowi jasno - masz okolo 2 godziny zanim zamek **'), nl,
    write('** zacznie sie budzic. Kazdy ruch kosztuje cenny czas! **'), nl, nl.

wejdz_do_pokoju :-
    rozejrzyj_sie.

/* ROZGLADANIE SIE */

rozejrzyj_sie :-
    \+ gra_aktywna,
    write('Gra sie zakonczyla. Wpisz "start." aby zaczac od nowa.'), nl, !.

rozejrzyj_sie :-
    i_am_at(Miejsce),
    nl, linia,
    nazwa_pokoju(Miejsce), nl,
    linia,
    opisz(Miejsce), nl,
    pokaz_czas,
    nl,
    pokaz_wyjscia(Miejsce),
    pokaz_dostepne_akcje(Miejsce),
    nl.

/* NAZWY POKOI */

nazwa_pokoju(szczyt_wiezy) :- write('=== SZCZYT WIEZY ===').
nazwa_pokoju(srodek_wiezy) :- write('=== SRODEK WIEZY ===').
nazwa_pokoju(parter_wiezy) :- write('=== PARTER WIEZY ===').
nazwa_pokoju(kuchnia) :- write('=== KUCHNIA ===').
nazwa_pokoju(kwatery_strazy) :- write('=== KWATERY STRAZY ===').
nazwa_pokoju(kwatery_sluzby) :- write('=== KWATERY SLUZBY ===').
nazwa_pokoju(warsztat) :- write('=== WARSZTAT ===').
nazwa_pokoju(sala_biesiadna) :- write('=== SALA BIESIADNA ===').
nazwa_pokoju(dziedziniec) :- write('=== DZIEDZINIEC ===').
nazwa_pokoju(sala_balowa) :- write('=== SALA BALOWA ===').
nazwa_pokoju(salon) :- write('=== SALON ===').
nazwa_pokoju(sala_tronowa) :- write('=== SALA TRONOWA ===').
nazwa_pokoju(biuro_szambelana) :- write('=== BIURO SZAMBELANA ===').
nazwa_pokoju(biuro_ksiecia) :- write('=== BIURO KSIECIA ===').
nazwa_pokoju(kwatery_rodziny) :- write('=== KWATERY RODZINY KSIECEJ ===').
nazwa_pokoju(sypialnia_ksiecia) :- write('=== SYPIALNIA KSIECIA ===').
nazwa_pokoju(astrolabium) :- write('=== ASTROLABIUM ===').
nazwa_pokoju(wyjscie_z_zamku) :- write('=== WYJSCIE Z ZAMKU ===').

/* OPISY POKOI */

opisz(szczyt_wiezy) :-
    write('Pokoj oswietlony jedynie przez swiatlo ksiezyca wdzierjace sie przez okno,'), nl,
    write('z ktorego skorzystales. Pelen zakurzonych rupieci i antykow.'), nl.

opisz(srodek_wiezy) :-
    ( oswietlone(srodek_wiezy) ->
        write('Ciemny pokoj, teraz rozswietlony plomieniem twojej swieczki.'), nl,
        write('Widzisz pelno nieuzywanych juz mebli. Kazdy element wyglada'), nl,
        write('jakby byl wart fortune, a jednak marnuje sie w tej sali.'), nl
    ;
        write('Ciemny pokoj, pelny nieuzywanych juz mebli. Kazdy element wyglada'), nl,
        write('jakby byl wart fortune, a jednak marnuje sie w tej ciemnej sali.'), nl,
        write('Jest zbyt ciemno, zeby cokolwiek dokladnie obejrzec.'), nl
    ),
    ( zapadnia_odgruzowana ->
        write('Na podlodze widzisz odgruzowana zapadnie prowadzaca na dol.'), nl
    ; zapadnia_znaleziona ->
        write('Na podlodze widzisz przysypana meblami zapadnie. Wymaga odgruzowania.'), nl
    ;
        true
    ).

opisz(parter_wiezy) :-
    write('Pokoj oswietlony jedynie przez swiatlo ksiezyca padajace przez samotna'), nl,
    write('krate w scianie. Zauwazasz drzwi prowadzace do glownej czesci zamku.'), nl.

opisz(kuchnia) :-
    write('Pomieszczenie, w ktorym jest malo przestrzeni - wszedzie stoja blaty,'), nl,
    write('kuchenki i paleniska, a na nich przerozne przybory kuchenne i artykuly'), nl,
    write('spozywcze. Zdaje sie, ze o tej nocnej porze nikt nie pracuje w kuchni.'), nl,
    ( \+ straze_zaalarmowane ->
        write('Slychac natomiast, ze zza drzwi oznaczonych symbolem halabardy'), nl,
        write('dobiegaja dzwieki hulanki - straznicy graja w karty.'), nl,
        write('Lepiej zeby cie nie uslyszeli...'), nl
    ;
        write('Zza drzwi kwatery strazy dobiega cisza - straznicy najwyrazniej'), nl,
        write('sa wciaz zaalarmowani po ostatnim incydencie.'), nl
    ).

opisz(kwatery_strazy) :-
    write('Natychmiast po wejsciu zostajesz zauwazony przez straze, ktore porzucaja'), nl,
    write('swoja gre w pokera i rzucaja sie w twoja strone!'), nl,
    write('Nie ma czasu na ucieczke, byc moze jest cos co cie uratuje...'), nl.

opisz(kwatery_sluzby) :-
    write('Zwykly pokoj sluzby z typowym wyposazeniem, ktore pozwala na utrzymanie'), nl,
    write('porzadku w calym zamku.'), nl.

opisz(warsztat) :-
    write('Prosty warsztat, ktorego sluzba uzywa do naprawiania przedmiotow'), nl,
    write('codziennego uzytku. Jedna sciana zawiera liczne polki z narzedziami'), nl,
    write('takimi jak mlotki, pily czy obcegi. Pod druga sciana znajduja sie'), nl,
    write('sprzety do wytwarzania tkanin i znaczna ilosc lnu.'), nl.

opisz(sala_biesiadna) :-
    write('Piekne i reprezentatywne pomieszczenie. Podloge pokrywaja drogo wyszywane'), nl,
    write('dywany, a na scianach wisza trofea wojenne oraz dziela sztuki. Na srodku'), nl,
    write('rozciaga sie dlugi solidny stol pelny resztek po jakiejs hucznej uczcie.'), nl,
    write('Nawet resztki sa tak przepelnione przepychem, ze przyciagaja twoj wzrok.'), nl.

opisz(dziedziniec) :-
    write('Dziedziniec zamkowy jest przyozdobiony licznymi krzewami i drzewami.'), nl,
    write('Na srodku stoi fontanna. W oddali widac potezna brame zamkowa.'), nl.

opisz(sala_balowa) :-
    write('Wchodzisz do ogromnej sali balowej. Sadzac po licznych dekoracjach'), nl,
    write('jeszcze za dnia odbywal sie tu bal. W rogu tej ogromnej i wystawnej'), nl,
    write('sali slyszysz ciche szlochanie. Gdy podchodzisz blizej widzisz mloda'), nl,
    write('kobiete w sukni balowej, ktora placze. Jej rozpacz jest tak wielka,'), nl,
    write('ze zdecydowanie nie udalo jej sie ciebie zauwazyc.'), nl.

opisz(salon) :-
    write('Wystawny salon w zamku ksiecia. Pod scianami znajduja sie wysokie'), nl,
    write('az po sam sufit regaly z ksiazkami. Na srodku znajduja sie kanapy'), nl,
    write('i stoly. Na stolach leza liczne ksiazki, czesc z nich jest otwarta.'), nl,
    write('Twoja uwage przykuwaja dwie dziwnie wystajace z regalu ksiazki -'), nl,
    write('jedna w kolorze niebieskim, a druga w kolorze czerwonym.'), nl.

opisz(sala_tronowa) :-
    write('Wchodzisz do majestatycznej sali tronowej. Na podwyzszeniu stoi'), nl,
    write('imponujacy tron zdobiony zlotymi ornamentami. Na oparciu tronu'), nl,
    write('wyryte jest slonce - herb rodu Leitdorf. Sciany pokrywaja arrasy'), nl,
    write('przedstawiajace historyczne bitwy. Sala jest pusta i cicha.'), nl.

opisz(biuro_szambelana) :-
    ( szambelan_zneutralizowany ->
        write('Pomieszczenie pelne papierologii z wyznaczona strefa sypialna.'), nl,
        write('Szambelan zostal zneutralizowany i nie stanowi juz zagrozenia.'), nl
    ;
        write('Pomieszczenie pelne papierologii z wyznaczona strefa sypialna.'), nl,
        write('Po jego obrebie chodzi szlachcic ubrany w szaty nadwornego urzednika.'), nl,
        write('Zdaje sie on miec zamkniete oczy i mowic do siebie.'), nl,
        write('Czyzby lunatykowal?'), nl
    ).

opisz(biuro_ksiecia) :-
    write('Ksiazecy gabinet jest jednym z najwystawniejszych pomieszczen w calym'), nl,
    write('zamku. Sciany zdobia liczne gobeliny przedstawiajace rodowe herby.'), nl,
    write('Na wejsciu ustawiono zbroje rycerskie. W centralnej czesci pomieszczenia'), nl,
    write('znajduje sie potezne debowe biurko, na ktorym znajduja sie liczne papiery'), nl,
    write('i kilka roznych ksiazek. Na biurku znajduje sie takze pusta popielniczka.'), nl,
    write('Nie jest to jednak zwykla popielniczka - jest to bardzo misternie zrobiony'), nl,
    write('krysztal, w ktorym wyryte sa liczne symbole.'), nl.

opisz(kwatery_rodziny) :-
    write('Izbe rozswietla lekko lagodne swiatlo ksiezyca widocznego za oknem.'), nl,
    write('W powietrzu unosi sie zapach drogich perfum.'), nl,
    ( psy_uspokojone ->
        write('Psy sa zajete i nie zwracaja na ciebie uwagi.'), nl
    ;
        write('Cisze co jakis czas przerywa dzwiek dobiegajacy z glebi komnaty.'), nl,
        write('Tam, zaraz obok zdobnego loza z baldachimem, lypie na ciebie'), nl,
        write('para slepii sliniaccych sie psow. Zauwazaja cie i zaczynaja'), nl,
        write('cicho warczec. Nie wygladaja na zadowolone...'), nl
    ).

opisz(sypialnia_ksiecia) :-
    ( ksiaze_spi ->
        write('Sypialnia ksiecia jest cicha. Ksiaze spi twardo w swoim lozu,'), nl,
        write('najwyrazniej pijany od whiskey. Nic go teraz nie obudzi.'), nl
    ;
        write('Sypialnia ksiecia nie jest cichym miejscem. Z jednej strony odwrocony'), nl,
        write('tylem do ciebie stoi ksiaze, ktory z calej sily uderza co chwila'), nl,
        write('mieczem w drewniana kukle. Po przeciwnej stronie sali ustawione jest'), nl,
        write('jego loze, przy ktorym stoi stolik nocny z kielichem i dzbankiem.'), nl,
        write('Jesli nie dasz sie zauwazyc zajetemu ksieciu, to moze nie wzbudzisz'), nl,
        write('zadnych podejrzen...'), nl
    ).

opisz(astrolabium) :-
    write('Pomieszczenie to, w przeciwienstwie do innych w zamku, nie jest zbudowane'), nl,
    write('na planie prostokata, lecz jest oparte na okregu. Na scianach wisza liczne'), nl,
    write('przyrzady sluzace prawdopodobnie do prowadzenia obliczen i obserwacji'), nl,
    write('astronomicznych. W srodkowej czesci pomieszczenia znajduje sie gigantyczny'), nl,
    write('model ukladu slonecznego.'), nl,
    ( lina_zamocowana ->
        write('Z okna zwisa lina, gotowa do zjazdu na dol.'), nl
    ;
        true
    ).

/* WYSWIETLANIE WYJSC */

pokaz_wyjscia(Miejsce) :-
    czas_na_przejscie(T),
    write('Przejscia:'), nl,
    pokaz_wyjscia_lista(Miejsce, T).

/* kwatery_strazy nie maja normalnych wyjsc */
pokaz_wyjscia_lista(kwatery_strazy, _) :-
    write('  Brak - musisz sie wydostac!'), nl, !.

pokaz_wyjscia_lista(Miejsce, T) :-
    forall(
        mozliwe_wyjscie(Miejsce, Cel),
        (write('  idz('), write(Cel), write(').  ('), write(T), write(' min)'), nl)
    ).

mozliwe_wyjscie(szczyt_wiezy, srodek_wiezy).
mozliwe_wyjscie(srodek_wiezy, parter_wiezy):- zapadnia_odgruzowana.
mozliwe_wyjscie(srodek_wiezy, szczyt_wiezy).
mozliwe_wyjscie(parter_wiezy, kuchnia).
mozliwe_wyjscie(parter_wiezy, srodek_wiezy).
mozliwe_wyjscie(kuchnia, parter_wiezy).
mozliwe_wyjscie(kuchnia, kwatery_sluzby).
mozliwe_wyjscie(kuchnia, sala_biesiadna).
mozliwe_wyjscie(kuchnia, kwatery_strazy) :- \+ straze_zaalarmowane.
mozliwe_wyjscie(kwatery_sluzby, kuchnia).
mozliwe_wyjscie(kwatery_sluzby, dziedziniec).
mozliwe_wyjscie(kwatery_sluzby, warsztat).
mozliwe_wyjscie(warsztat, kwatery_sluzby).
mozliwe_wyjscie(sala_biesiadna, dziedziniec).
mozliwe_wyjscie(sala_biesiadna, biuro_szambelana).
mozliwe_wyjscie(sala_biesiadna, sala_balowa).
mozliwe_wyjscie(sala_biesiadna, kuchnia).
mozliwe_wyjscie(dziedziniec, sala_biesiadna).
mozliwe_wyjscie(dziedziniec, kwatery_sluzby).
mozliwe_wyjscie(dziedziniec, wyjscie_z_zamku).
mozliwe_wyjscie(sala_balowa, sala_biesiadna).
mozliwe_wyjscie(sala_balowa, salon).
mozliwe_wyjscie(salon, sala_balowa).
mozliwe_wyjscie(salon, sala_tronowa).
mozliwe_wyjscie(salon, biuro_ksiecia).
mozliwe_wyjscie(sala_tronowa, salon).
mozliwe_wyjscie(biuro_szambelana, sala_biesiadna).
mozliwe_wyjscie(biuro_szambelana, kwatery_rodziny).
mozliwe_wyjscie(biuro_ksiecia, salon).
mozliwe_wyjscie(biuro_ksiecia, sypialnia_ksiecia).
mozliwe_wyjscie(kwatery_rodziny, biuro_szambelana).
mozliwe_wyjscie(kwatery_rodziny, sypialnia_ksiecia).
mozliwe_wyjscie(sypialnia_ksiecia, kwatery_rodziny).
mozliwe_wyjscie(sypialnia_ksiecia, biuro_ksiecia).
mozliwe_wyjscie(sypialnia_ksiecia, astrolabium).
mozliwe_wyjscie(astrolabium, sypialnia_ksiecia).
mozliwe_wyjscie(astrolabium, wyjscie_z_zamku) :- lina_zamocowana.

/* WYSWIETLANIE DOSTEPNYCH AKCJI */

pokaz_dostepne_akcje(Miejsce) :-
    czas_na_przeszukanie(TP),
    ( \+ przeszukano(Miejsce), mozna_przeszukac(Miejsce) ->
        write('Przeszukiwanie:'), nl,
        write('  przeszukaj.  ('), write(TP), write(' min)'), nl
    ;
        true
    ),
    write('Akcje dodatkowe:'), nl,
    pokaz_akcje_dodatkowe(Miejsce),
    write('Ekwipunek:'), nl,
    write('  ekwipunek.          - Pokaz ekwipunek'), nl,
    write('  uzyj(Przedmiot).    - Uzyj przedmiotu (0 min)'), nl,
    write('Inne:'), nl,
    write('  czas.               - Sprawdz pozostaly czas'), nl,
    write('  rozejrzyj_sie.      - Rozejrzyj sie ponownie'), nl,
    write('  instrukcje.         - Pokaz instrukcje'), nl.

/* Czy pokoj mozna przeszukac */
mozna_przeszukac(szczyt_wiezy).
mozna_przeszukac(srodek_wiezy) :- oswietlone(srodek_wiezy).
mozna_przeszukac(kuchnia).
mozna_przeszukac(kwatery_sluzby).
mozna_przeszukac(warsztat).
mozna_przeszukac(sala_biesiadna).
mozna_przeszukac(dziedziniec).
mozna_przeszukac(sala_balowa).
mozna_przeszukac(salon).
mozna_przeszukac(kwatery_rodziny) :- psy_uspokojone.
mozna_przeszukac(biuro_szambelana).
mozna_przeszukac(sypialnia_ksiecia) :- ksiaze_spi.

/* WYSWIETLANIE AKCJI DODATKOWYCH */

pokaz_akcje_dodatkowe(szczyt_wiezy) :-
    write('  wyjdz_oknem (opusc zamek)'), nl, !.

pokaz_akcje_dodatkowe(kuchnia) :-
    ( straze_nadchodza ->
        write('  ukryj_w_kotle.      - Ukryj sie w kotle (0 min)'), nl,
        write('  ukryj_pod_stolem.   - Ukryj sie pod stolem (0 min)'), nl,
        write('  ukryj_w_piecu.      - Ukryj sie w piecu (0 min)'), nl
    ;
        true
    ), !.

pokaz_akcje_dodatkowe(kwatery_sluzby) :-
    ( \+ stroj_pokojowki ->
        write('  ubierz_stroj.       - Ubierz stroj pokojowki (2 min)'), nl
    ;
        true
    ), !.

pokaz_akcje_dodatkowe(warsztat) :-
    ( \+ holding(lina) ->
        write('  plec_line.          - Dokoncz plecenie liny (4 min)'), nl
    ;
        true
    ),
    ( holding(sztylet), \+ noz_naostrzony ->
        write('  naostrz_sztylet.    - Naostrz sztylet (3 min)'), nl
    ;
        true
    ), !.

pokaz_akcje_dodatkowe(sala_biesiadna) :-
    write('  skosztuj_jedzenie.  - Skosztuj jedzenia ze stolu (3 min)'), nl,
    write('  usiadz_na_tronie.   - Usiadz na tronie (2 min)'), nl, !.

pokaz_akcje_dodatkowe(dziedziniec) :-
    write('  usiadz_na_lawce.    - Usiadz na lawce (2 min)'), nl,
    write('  zobacz_brame.       - Obejrzyj brame zamkowa (2 min)'), nl,
    write('  spacer_po_ogrodach. - Przejdz sie po ogrodach (3 min)'), nl, !.

pokaz_akcje_dodatkowe(sala_balowa) :-
    write('  porozmawiaj.        - Porozmawiaj z ksiezniczka (5 min)'), nl, !.

pokaz_akcje_dodatkowe(salon) :-
    write('  wysun_czerwona.     - Wysun czerwona ksiazke (1 min)'), nl,
    write('  wysun_niebieska.    - Wysun niebieska ksiazke (1 min)'), nl, !.

pokaz_akcje_dodatkowe(biuro_ksiecia) :-
    write('  czytaj_ksiazke.     - Zacznij czytac ksiazke (?? min)'), nl, !.

pokaz_akcje_dodatkowe(sypialnia_ksiecia) :-
    ( \+ ksiaze_spi ->
        write('  zmierz_sie.         - Zmierz sie z ksieciem (0 min)'), nl
    ;
        true
    ),
    ( tajne_przejscie_odkryte ->
        write('  uzyj_przejscia.     - Skorzystaj z tajnego przejscia (0 min)'), nl
    ;
        true
    ), !.

pokaz_akcje_dodatkowe(astrolabium) :-
    write('  zbadaj_merkurego.   - Zbadaj model Merkurego (2 min)'), nl,
    write('  zbadaj_wenus.       - Zbadaj model Wenus (2 min)'), nl,
    write('  zbadaj_ziemie.      - Zbadaj model Ziemi (2 min)'), nl,
    write('  zbadaj_marsa.       - Zbadaj model Marsa (2 min)'), nl,
    write('  zbadaj_jowisza.     - Zbadaj model Jowisza (2 min)'), nl,
    write('  zbadaj_saturna.     - Zbadaj model Saturna (2 min)'), nl,
    write('  zbadaj_urana.       - Zbadaj model Urana (2 min)'), nl,
    write('  zbadaj_neptuna.     - Zbadaj model Neptuna (2 min)'), nl,
    write('  zbadaj_ksiezyc.     - Zbadaj model Ksiezyca (2 min)'), nl,
    write('  zbadaj_slonce.      - Zbadaj model Slonca (2 min)'), nl, !.

pokaz_akcje_dodatkowe(kwatery_rodziny) :-
    ( psy_uspokojone, przeszukano(kwatery_rodziny) ->
        write('  kolysanka.          - Zaspiewaj kolysanke dzieciom (3 min)'), nl
    ;
        true
    ), !.

pokaz_akcje_dodatkowe(_) :-
    write('  (brak)'), nl.

/* PRZESZUKIWANIE */

przeszukaj :-
    \+ gra_aktywna,
    write('Gra sie zakonczyla.'), nl, !.

przeszukaj :-
    straze_nadchodza,
    write('Nie masz czasu na przeszukiwanie! Straze nadchodza!'), nl, !.

przeszukaj :-
    szambelan_obudzony,
    write('Nie czas na przeszukiwanie! Szambelan na ciebie patrzy!'), nl, !.

przeszukaj :-
    i_am_at(Miejsce),
    przeszukano(Miejsce),
    write('Juz przeszukales to pomieszczenie.'), nl, !.

przeszukaj :-
    i_am_at(Miejsce),
    \+ mozna_przeszukac(Miejsce),
    write('Nie mozesz przeszukac tego pomieszczenia.'), nl, !.

przeszukaj :-
    i_am_at(Miejsce),
    czas_na_przeszukanie(T),
    assert(przeszukano(Miejsce)),
    odejmij_czas(T),
    gra_aktywna,
    efekt_przeszukania(Miejsce), !.

przeszukaj :- !. /* czas sie skonczyl */

/* Przeszukania pokoi */

efekt_przeszukania(szczyt_wiezy) :-
    nl,
    write('Przeszukujac pokoj, znajdujesz wielki zdobiony herb ksiecia z namalowanym'), nl,
    write('zlota farba sloncem pelnym gniewu. Ciekawe...'), nl,
    nl,
    write('** UWAGA: Przeszukiwanie pokoju generuje halas! Badz ostrozny! **'), nl.

efekt_przeszukania(srodek_wiezy) :-
    nl,
    write('Przy swietle swieczki dostrzegasz przysypana meblami zapadnie w podlodze!'), nl,
    write('Wyglada na to, ze prowadzi na dol. Wymaga odgruzowania.'), nl,
    assert(zapadnia_znaleziona),
    nl,
    write('** UWAGA: Przeszukiwanie generuje halas! Na szczescie tutaj nikogo nie ma. **'), nl.

efekt_przeszukania(kuchnia) :-
    nl,
    write('Przeszukujac kuchnie, znajdujesz nadgryzione przez psy kosci.'), nl,
    write('Zabierasz je do ekwipunku.'), nl,
    assert(holding(nadgryzione_kosci)),
    nl,
    write('** Nagle slyszysz kroki! Straznicy z kwatery strazy uslyszeli halas **'), nl,
    write('** i ida sprawdzic co sie dzieje! Nie masz czasu uciekac do innego **'), nl,
    write('** pokoju - musisz sie ukryc TUTAJ! **'), nl,
    nl,
    assert(straze_nadchodza),
    assert(straze_zaalarmowane),
    write('Dostepne akcje:'), nl,
    write('  ukryj_w_kotle.      - Ukryj sie w kotle'), nl,
    write('  ukryj_pod_stolem.   - Ukryj sie pod stolem'), nl,
    write('  ukryj_w_piecu.      - Ukryj sie w piecu'), nl,
    write('Ekwipunek:'), nl,
    write('  ekwipunek.          - Pokaz ekwipunek'), nl,
    write('  uzyj(Przedmiot).    - Uzyj przedmiotu (0 min)'), nl.

efekt_przeszukania(kwatery_sluzby) :-
    nl,
    write('Przeszukujac pokoj sluzby, znajdujesz klucz w jednej z szuflad.'), nl,
    write('Wyglada, jakby pasował do drzwi z solidnym zamkiem...'), nl,
    assert(holding(zloty_klucz)),
    nl,
    write('** Przeszukiwanie generuje halas! Miej sie na bacznosci. **'), nl.

efekt_przeszukania(warsztat) :-
    nl, write('Przeszukujesz warsztat, ale nie znajdujesz nic ciekawego.'), nl.

efekt_przeszukania(sala_biesiadna) :-
    nl,
    write('Przygladajac sie uwazniej scianom, dostrzegasz gobeliny z herbem slonca...'), nl,
    nl,
    write('** Przeszukiwanie generuje halas! **'), nl.

efekt_przeszukania(dziedziniec) :-
    nl,
    write('Przeszukujac trawe wokol fontanny, znajdujesz mala monete,'), nl,
    write('ktora ktos zgubil. Zabierasz ja.'), nl,
    assert(holding(mala_moneta)),
    nl,
    write('** Przeszukiwanie generuje halas! **'), nl.

efekt_przeszukania(sala_balowa) :-
    nl, write('Przeszukujesz sale balowa, ale nie znajdujesz nic uzytecznego.'), nl.

efekt_przeszukania(salon) :-
    nl,
    write('Przeszukujac ksiazki rozrzucone po pokoju, znajdujesz w polowie'), nl,
    write('wypalone cygaro. Zabierasz je - moze sie przyda.'), nl,
    assert(holding(cygaro)),
    nl,
    write('** Przeszukiwanie generuje halas! **'), nl.

efekt_przeszukania(biuro_szambelana) :-
    (   \+ szambelan_zneutralizowany
    ->  nl,
        write('Przeszukujac biuro, przypadkowo przewracasz stos dokumentow!'), nl,
        write('Halas budzi szambelana z lunatykowania!'), nl,
        nl,
        write('"Co?! Kto tu jest?! STRAZE!!" - krzyczy szambelan.'), nl,
        write('Musisz natychmiast zareagowac!'), nl,
        nl,
        assert(szambelan_obudzony),
        write('Szybko! Uzyj przedmiotu.'), nl
    ;   write('Przeszukujesz stosy papierow ale nie znajdujesz nic watrtego uwagi.'), nl
    ).

efekt_przeszukania(kwatery_rodziny) :-
    nl,
    write('Za zaslona znajdujesz spiace w swoich lozeczkach dzieci ksiecia.'), nl,
    write('Spia spokojnie, slodko pochrapujac.'), nl.

efekt_przeszukania(sypialnia_ksiecia) :-
    nl,
    write('Przy chrapiacym glosno ksieciu skradasz sie wzdluz sciany.'), nl,
    write('Za jedna z tkanin zdobiących sciane wyczuwasz palcami'), nl,
    write('ukryte wcięcie. Naciskasz - fragment muru odsuwa się bezglosnie,'), nl,
    write('ukazujac wąskie przejscie, ktorym wieje nocnym chlodem.'), nl,
    write('Tajne przejscie prowadzi wprost poza mury zamku!'), nl,
    assert(tajne_przejscie_odkryte).

efekt_przeszukania(_) :-
    nl, write('Nie znajdujesz nic ciekawego.'), nl.

/* EKWIPUNEK */

ekwipunek :-
    write('=== EKWIPUNEK ==='), nl,
    write('<wpisz ta nazwe przedmiotu by uzyc>'), nl,
    ( holding(_) ->
        forall(holding(X), (write('  - '), nazwa_przedmiotu(X), nl))
    ;
        write('  (pusty)'), nl
    ),
    write('================='), nl.

nazwa_przedmiotu(lom) :- write('Lom <lom>').
nazwa_przedmiotu(sztylet) :- write('Sztylet <sztylet>').
nazwa_przedmiotu(ostry_sztylet) :- write('Ostry sztylet <ostry_sztylet>').
nazwa_przedmiotu(bomba_dymna) :- write('Bomba dymna (jednorazowa) <bomba_dymna>').
nazwa_przedmiotu(swieczka) :- write('Swieczka <swieczka>').
nazwa_przedmiotu(nadgryzione_kosci) :- write('Nadgryzione kosci <nadgryzione_kosci>').
nazwa_przedmiotu(mala_moneta) :- write('Mala moneta <mala_moneta>').
nazwa_przedmiotu(zabawka_dla_psow) :- write('Pluszowy bobr (zabawka dla psow) <zabawka_dla_psow>').
nazwa_przedmiotu(lina) :- write('Lina <lina>').
nazwa_przedmiotu(cygaro) :- write('Cygaro (w polowie wypalone) <cygaro>').
nazwa_przedmiotu(butelka_whiskey) :- write('Butelka whiskey (do polowy pelna) <butelka_whiskey>').
nazwa_przedmiotu(zloty_klucz) :- write('Złoty klucz <zloty_klucz>').
nazwa_przedmiotu(zeliwny_klucz) :- write('Żeliwny klucz <zeliwny_klucz>').
nazwa_przedmiotu(krysztalowa_kula) :- write('*** Krysztalowa kula ***').
nazwa_przedmiotu(stroj_pokojowki_item) :- write('Stroj pokojowki (zalozony) <stroj_pokojowki_item>').
nazwa_przedmiotu(medalik_slonce) :- write('Medalik z wizerunkiem slonca <medalik_slonce>').
nazwa_przedmiotu(X) :- write(X).

/* UZYCIE PRZEDMIOTOW */

uzyj(_) :-
    \+ gra_aktywna,
    write('Gra sie zakonczyla.'), nl, !.

uzyj(X) :-
    \+ holding(X),
    write('Nie masz tego przedmiotu w ekwipunku.'), nl, !.

/* --- SRODEK WIEZY --- */
uzyj(swieczka) :-
    i_am_at(srodek_wiezy),
    \+ oswietlone(srodek_wiezy), !,
    write('Zapalasz swieczke. Pomieszczenie rozswietla sie cieplym blaskiem.'), nl,
    write('Teraz mozesz dokladnie obejrzec to, co sie tu znajduje.'), nl,
    assert(oswietlone(srodek_wiezy)).

uzyj(lom) :-
    i_am_at(srodek_wiezy),
    oswietlone(srodek_wiezy),
    zapadnia_znaleziona,
    \+ zapadnia_odgruzowana, !,
    write('Chwytasz lom i z calej sily odgruzowujesz zapadnie.'), nl,
    write('Po chwili ciezkiej pracy przejscie na dol jest wolne!'), nl,
    assert(zapadnia_odgruzowana).

uzyj(lom) :-
    i_am_at(srodek_wiezy),
    \+ oswietlone(srodek_wiezy), !,
    write('Jest zbyt ciemno, zeby uzywac lomu. Potrzebujesz swiatla.'), nl.

uzyj(lom) :-
    i_am_at(srodek_wiezy),
    \+ zapadnia_znaleziona, !,
    write('Machasz lomem w ciemnosci, ale nie wiesz czego szukac.'), nl,
    write('Moze powinienes najpierw przeszukac pomieszczenie?'), nl.

/* --- KUCHNIA - bomba dymna przy straznikach --- */
uzyj(bomba_dymna) :-
    i_am_at(kuchnia),
    straze_nadchodza, !,
    write('Rzucasz bombe dymna pod nogi wchodzacym straznikom!'), nl,
    write('Gesty dym wypelnia kuchnie. Straze kasla i nie widza nic.'), nl,
    write('Masz chwile na ucieczke!'), nl,
    retract(holding(bomba_dymna)),
    retract(straze_nadchodza),
    nl,
    write('Dokad uciekasz?'), nl,
    write('  idz(kwatery_sluzby).'), nl,
    write('  idz(sala_biesiadna).'), nl.

/* --- KWATERY STRAZY - bomba dymna --- */
uzyj(bomba_dymna) :-
    i_am_at(kwatery_strazy), !,
    write('Rzucasz bombe dymna prosto w zblizajacych sie straznikow!'), nl,
    write('Gesty dym wypelnia pomieszczenie. W zamieszaniu masz szanse uciec!'), nl,
    retract(holding(bomba_dymna)),
    assert(straze_zaalarmowane),
    nl,
    write('Dokad uciekasz?'), nl,
    write('  idz(kwatery_sluzby).'), nl,
    write('  idz(sala_biesiadna).'), nl.

/* --- BIURO SZAMBELANA --- */
uzyj(sztylet) :-
    i_am_at(biuro_szambelana),
    \+ szambelan_zneutralizowany, !,
    write('Wyciagasz sztylet i cichym, precyzyjnym ruchem pozbywasz sie szambelana.'), nl,
    write('To brudna robota, ale konieczna. Juz nie stanowi zagrozenia.'), nl,
    ( szambelan_obudzony -> retract(szambelan_obudzony) ; true ),
    assert(szambelan_zneutralizowany).

uzyj(ostry_sztylet) :-
    i_am_at(biuro_szambelana),
    \+ szambelan_zneutralizowany, !,
    write('Wyciagasz naostrzony sztylet i cichym, precyzyjnym ruchem pozbywasz'), nl,
    write('sie szambelana. Ostrze wchodzi jak w maslo. Juz nie stanowi zagrozenia.'), nl,
    ( szambelan_obudzony -> retract(szambelan_obudzony) ; true ),
    assert(szambelan_zneutralizowany).

uzyj(bomba_dymna) :-
    i_am_at(biuro_szambelana),
    \+ szambelan_zneutralizowany, !,
    write('Rzucasz bombe dymna. Gesty dym wypelnia pomieszczenie.'), nl,
    write('Szambelan kasle, potyka sie i traci przytomnosc. Juz ci nie zagrozi.'), nl,
    retract(holding(bomba_dymna)),
    ( szambelan_obudzony -> retract(szambelan_obudzony) ; true ),
    assert(szambelan_zneutralizowany).

uzyj(lina) :-
    i_am_at(biuro_szambelana),
    \+ szambelan_zneutralizowany, !,
    write('Podchodzisz cicho do lunatykujacego szambelana i sprawnie wiazesz go lina.'), nl,
    write('Knebluesz mu usta szmatka ze stolika. Juz ci nie zagrozi.'), nl,
    retract(holding(lina)),
    ( szambelan_obudzony -> retract(szambelan_obudzony) ; true ),
    assert(szambelan_zneutralizowany).

/* --- WARSZTAT - swieczka --- */
uzyj(swieczka) :-
    i_am_at(warsztat), !,
    write('Zapalasz swieczke i rozgladasz sie uwaznie. Nagle dostrzegasz'), nl,
    write('blysk w posadzce. Pochylasz sie - jest to drobny medalik'), nl,
    write('przedstawiajacy wizerunek slonca. Zabierasz go.'), nl,
    assert(holding(medalik_slonce)).

/* --- KWATERY RODZINY - przedmioty na psy --- */
uzyj(nadgryzione_kosci) :-
    i_am_at(kwatery_rodziny),
    \+ psy_uspokojone, !,
    write('Szybkim ruchem wyjmujesz kosci spod pazuchy i rzucasz je na podloge.'), nl,
    write('Rozwscieczone psy natychmiast traca toba zainteresowanie,'), nl,
    write('ze smakiem rzucajac sie na kosci.'), nl,
    retract(holding(nadgryzione_kosci)),
    assert(psy_uspokojone).

uzyj(zabawka_dla_psow) :-
    i_am_at(kwatery_rodziny),
    \+ psy_uspokojone, !,
    write('Aport! Rzucasz pluszowego bobra w kat pokoju. Psy, uradowane,'), nl,
    write('pedza za zabawka. Jeden z nich chwyta pluszaka, a pozostale'), nl,
    write('z werwa probuja mu go wyrwac. Warczenie ustaje, a znad loza'), nl,
    write('wystaja jedynie wesolo merdajace ogony. Psy kompletnie zapominaja'), nl,
    write('o twoim istnieniu.'), nl,
    retract(holding(zabawka_dla_psow)),
    assert(psy_uspokojone).

/* Jakikolwiek inny przedmiot na psy = smierc */
uzyj(X) :-
    i_am_at(kwatery_rodziny),
    \+ psy_uspokojone,
    X \= nadgryzione_kosci,
    X \= zabawka_dla_psow, !,
    nl, linia,
    write('Kosztowny blad...'), nl, nl,
    write('Rozwscieczone psy rzucaja sie na ciebie. Kly pierwszego psa zatapiaja'), nl,
    write('sie w twojej lewej lydce, a ty slyszysz tylko chrzpot wlasnych'), nl,
    write('pekajacych sciegien. Czujesz nagly, przeszywajacy bol, ktory zwala'), nl,
    write('cie z nog. Z jekiem upadasz na kolana, widzac jak drugi pies juz'), nl,
    write('dociera do ciebie. Z glosnym charknieciem chwyta cie za gardlo.'), nl,
    write('Czujesz cuchnacy oddech, a lepka struga psiej sliny splywa na twoj'), nl,
    write('policzek. Probujesz krzyknac, ale z twojego gardla nie wydobywa sie'), nl,
    write('zaden dzwiek. Krew tryska na drogi jedwabny dywan.'), nl,
    write('Nie czujesz juz nawet bolu.'), nl, nl,
    write('Ostatnie, co widzisz przed zapadnieciem calkowitej ciemnosci, to maly,'), nl,
    write('spiacy chlopiec, ktory powoli otwiera oczy, patrzy sie na ciebie'), nl,
    write('wielkimi zrenicami, i cieniutkim glosem krzyczy "Fafik!"...'), nl,
    linia, nl,
    write('Zostales rozszarpany zywcem przez psy ksiecia.'), nl,
    koniec_gry.

/* --- SYPIALNIA KSIECIA - whiskey --- */
uzyj(butelka_whiskey) :-
    i_am_at(sypialnia_ksiecia),
    \+ ksiaze_spi, !,
    write('Skradasz sie cicho do stolika nocnego i dolewasz whiskey do dzbanka'), nl,
    write('z napojem ksiecia. Ksiaze jest tak pochloniety treningiem, ze nic'), nl,
    write('nie zauwaza. Gdy wroci do picia, twarda whiskey szybko go uspi.'), nl,
    retract(holding(butelka_whiskey)),
    assert(ksiaze_spi).

/* --- BIURO KSIECIA - cygaro --- */
uzyj(cygaro) :-
    i_am_at(biuro_ksiecia), !,
    write('Odkladasz cygaro do misternej popielniczki. Nagle zdajesz sobie sprawe,'), nl,
    write('ze posiada ona drugie dno! Gdy zdejmujesz gorna czesc, twoim oczom'), nl,
    write('ukazuja sie ciężkie żeliwne klucze...'), nl,
    write('Zabierasz je natychmiast!'), nl,
    retract(holding(cygaro)),
    assert(holding(zeliwny_klucz)).

/* --- SALON - klucz --- */
uzyj(zloty_klucz) :-
    i_am_at(salon),
    \+ wydarzenie(drzwi_biura_otwarte), !,
    write('Przekrecasz klucz w zamku drzwi prowadzacych do biura ksiecia.'), nl,
    write('Slychac cichy trzask - drzwi sa teraz otwarte!'), nl,
    assert(wydarzenie(drzwi_biura_otwarte)).

/* --- DZIEDZINIEC - moneta --- */
uzyj(mala_moneta) :-
    i_am_at(dziedziniec), !,
    write('Wrzucasz monete do fontanny. Moneta z cichym pluskiem znika w wodzie.'), nl,
    write('Moze przyniesie szczescie?'), nl,
    retract(holding(mala_moneta)).

/* --- DZIEDZINIEC - klucze do bramy --- */
uzyj(zeliwny_klucz) :-
    i_am_at(dziedziniec),
    \+ brama_otwarta, !,
    write('Wkladasz klucze do zamka bramy i przekrecasz. Z metalicznym zgrzytem'), nl,
    write('brama uchyla sie. Droga ucieczki jest otwarta!'), nl,
    assert(brama_otwarta).

/* --- ASTROLABIUM - lina --- */
uzyj(lina) :-
    i_am_at(astrolabium),
    \+ lina_zamocowana, !,
    write('Mocujesz line przy oknie. Teraz mozesz bezpiecznie zjechac na dol'), nl,
    write('i wydostac sie z zamku!'), nl,
    retract(holding(lina)),
    assert(lina_zamocowana).

/* --- Domyslne uzycie - brak efektu --- */
uzyj(X) :-
    holding(X),
    write('Uzycie '), nazwa_przedmiotu(X), write(' nie daje zadnego efektu w tym miejscu.'), nl, !.

/* AKCJE DODATKOWE */

/* --- KUCHNIA: ukrywanie sie przed straznikami --- */

ukryj_w_kotle :-
    i_am_at(kuchnia), straze_nadchodza, !,
    write('Wskakujesz do wielkiego kotla i zamykasz pokrywe!'), nl,
    write('Straze wchodza do kuchni, rozgladaja sie, burca cos pod nosem'), nl,
    write('i po chwili wychodza. Udalo sie!'), nl,
    retract(straze_nadchodza),
    nl,
    write('Wychodzisz z kotla. Mozesz teraz bezpiecznie przejsc dalej.'), nl,
    write('  idz(kwatery_sluzby).'), nl,
    write('  idz(sala_biesiadna).'), nl.
ukryj_w_kotle :- write('Nie ma powodu, zeby chowac sie w kotle.'), nl.

ukryj_pod_stolem :-
    i_am_at(kuchnia), straze_nadchodza, !,
    nl, linia,
    write('Chowasz sie pod stolem, ale niestety twoja noga wystaje.'), nl,
    write('Jeden ze straznikow zauwaza cie natychmiast.'), nl,
    write('"A kogo my tu mamy?!" - krzyczy straznik, wyciagajac cie za noge.'), nl,
    write('Zostajesz pojmany przez straze zamkowa.'), nl,
    linia,
    koniec_gry.
ukryj_pod_stolem :- write('Nie ma powodu, zeby chowac sie pod stolem.'), nl.

ukryj_w_piecu :-
    i_am_at(kuchnia), straze_nadchodza, !,
    write('Wciskasz sie do wychlodzonego pieca! Na szczescie nie pali sie w nim ogien.'), nl,
    write('Straze wchodza, rozgladaja sie i po chwili wychodza mruczac o szczurach.'), nl,
    write('Udalo sie!'), nl,
    retract(straze_nadchodza),
    nl,
    write('Wychodzisz z pieca caly w sadzy. Mozesz przejsc dalej.'), nl,
    write('  idz(kwatery_sluzby).'), nl,
    write('  idz(sala_biesiadna).'), nl.
ukryj_w_piecu :- write('Nie ma powodu, zeby chowac sie w piecu.'), nl.

/* --- KWATERY SLUZBY: stroj pokojowki --- */

ubierz_stroj :-
    i_am_at(kwatery_sluzby),
    \+ stroj_pokojowki, !,
    odejmij_czas(2),
    ( gra_aktywna ->
        write('Zakladasz stroj pokojowki znaleziony w szafie. Czujesz sie...'), nl,
        write('dziwnie. Ale przynajmniej mozesz udawac, ze tu pracujesz,'), nl,
        write('gdyby ktos cie zobaczyl.'), nl,
        assert(stroj_pokojowki)
    ; true ).
ubierz_stroj :-
    stroj_pokojowki, !,
    write('Juz masz na sobie stroj pokojowki.'), nl.
ubierz_stroj :- write('Nie mozesz tego tutaj zrobic.'), nl.

/* --- WARSZTAT: plecenie liny i ostrzenie sztyletu --- */

plec_line :-
    i_am_at(warsztat),
    \+ holding(lina), !,
    odejmij_czas(4),
    ( gra_aktywna ->
        write('Siadasz przy krosnach i konczysz plecenie jednej z lin.'), nl,
        write('Po chwili ciezkiej pracy trzymasz w rekach solidna line!'), nl,
        assert(holding(lina))
    ; true ).
plec_line :-
    holding(lina), !,
    write('Masz juz line.'), nl.
plec_line :- write('Nie mozesz tego tutaj zrobic.'), nl.

naostrz_sztylet :-
    i_am_at(warsztat),
    holding(sztylet),
    \+ noz_naostrzony, !,
    odejmij_czas(3),
    ( gra_aktywna ->
        write('Bierzesz sztylet i ostrzysz go na kamieniu szlifierskim.'), nl,
        write('Po chwili ostrze jest ostre jak brzytwa.'), nl,
        retract(holding(sztylet)),
        assert(holding(ostry_sztylet)),
        assert(noz_naostrzony)
    ; true ).
naostrz_sztylet :-
    noz_naostrzony, !,
    write('Sztylet jest juz naostrzony.'), nl.
naostrz_sztylet :- write('Nie mozesz tego tutaj zrobic.'), nl.

/* --- SALA BIESIADNA: jedzenie i tron --- */

skosztuj_jedzenie :-
    i_am_at(sala_biesiadna), !,
    odejmij_czas(3),
    ( gra_aktywna ->
        write('Kosztujesz resztek ze szlacheckiego stolu. Pyszne! Wyszukane'), nl,
        write('dania, jakich nie jadasz na co dzien. Pieczony bazant, tarta'), nl,
        write('z owocami morza, wino... Smakuje pysznie.'), nl
    ; true ).
skosztuj_jedzenie :- write('Nie mozesz tego tutaj zrobic.'), nl.

usiadz_na_tronie :-
    i_am_at(sala_biesiadna), !,
    odejmij_czas(2),
    ( gra_aktywna ->
        write('Siadasz na tronie. Czujesz poczucie dumy - przez chwile jestes'), nl,
        write('ksieciem! Rozgladajac sie z tronu, dostrzegasz pieknie mieniacce'), nl,
        write('sie w swietle swiec zlocone slonce wyrzezbione na suficie.'), nl,
        write('Kolejne slonce w tym zamku...'), nl
    ; true ).
usiadz_na_tronie :- write('Nie mozesz tego tutaj zrobic.'), nl.

/* --- DZIEDZINIEC: lawka, brama, spacer --- */

usiadz_na_lawce :-
    i_am_at(dziedziniec), !,
    odejmij_czas(2),
    ( gra_aktywna ->
        write('Siadasz na lawce i rozgladasz sie dookola. Ogrod jest przepiekny.'), nl,
        write('Na samym jego srodku stoi fontanna, ktorej szczyt zdobi maly kanarek.'), nl,
        write('Zdajesz sobie sprawe, ze bardzo lubisz kanarki.'), nl
    ; true ).
usiadz_na_lawce :- write('Nie mozesz tego tutaj zrobic.'), nl.

zobacz_brame :-
    i_am_at(dziedziniec), !,
    odejmij_czas(2),
    ( gra_aktywna ->
        write('Wejscia strzeze potezna brama zamknieta na klucz. Wysokie zlote prety'), nl,
        write('chronia dostepu do czesci, w ktorej ty juz i tak jestes. Na wysokosci'), nl,
        write('twoich oczu widzisz zdobienia, ktore przedstawiaja herb ksiecia,'), nl,
        write('to jest zlote slonce.'), nl,
        ( brama_otwarta ->
            write('Brama jest obecnie otwarta.'), nl
        ;
            write('Brama jest zamknieta na klucz.'), nl
        )
    ; true ).
zobacz_brame :- write('Nie mozesz tego tutaj zrobic.'), nl.

spacer_po_ogrodach :-
    i_am_at(dziedziniec),
    \+ holding(zabawka_dla_psow), !,
    odejmij_czas(3),
    ( gra_aktywna ->
        write('Przechadzasz sie po ogrodach, gdy nagle twoja uwage przykuwa'), nl,
        write('zabawka dla psow lezaca gdzies w krzakach. Jest to pluszowy bobr,'), nl,
        write('ktory ewidentnie byl wielokrotnie uzywany przez psy lub inne'), nl,
        write('zwierzeta. Zabierasz go - moze sie przyda.'), nl,
        assert(holding(zabawka_dla_psow))
    ; true ).
spacer_po_ogrodach :-
    i_am_at(dziedziniec),
    holding(zabawka_dla_psow), !,
    odejmij_czas(3),
    ( gra_aktywna ->
        write('Przechadzasz sie po ogrodach. Jest pieknie, ale nie znajdujesz'), nl,
        write('juz nic ciekawego.'), nl
    ; true ).
spacer_po_ogrodach :- write('Nie mozesz tego tutaj zrobic.'), nl.

/* --- SALA BALOWA: rozmowa z ksiezniczka --- */

porozmawiaj :-
    i_am_at(sala_balowa), !,
    odejmij_czas(5),
    ( gra_aktywna ->
        write('Podchodzisz do placzacej kobiety...'), nl, nl,
        assert(rozmowa_aktywna),
        assert(rozmowa_stan(0)),
        pokaz_dialog(0)
    ; true ).
porozmawiaj :- write('Nie ma tu nikogo, z kim moglbys porozmawiac.'), nl.

/* --- SALON: ksiazki --- */

wysun_czerwona :-
    i_am_at(salon), !,
    odejmij_czas(1),
    ( gra_aktywna ->
        write('Wysuwasz czerwona ksiazke... Za nia znajduje sie jedynie tyl szafy.'), nl,
        write('Nic ciekawego.'), nl
    ; true ).
wysun_czerwona :- write('Nie mozesz tego tutaj zrobic.'), nl.

wysun_niebieska :-
    i_am_at(salon),
    \+ holding(butelka_whiskey), !,
    odejmij_czas(1),
    ( gra_aktywna ->
        write('Wysuwasz niebieska ksiazke... Za nia schowana jest butelka dosc'), nl,
        write('drogiego trunku - whiskey! Co prawda jest ona jedynie do polowy'), nl,
        write('pelna, ale zabierasz ja.'), nl,
        assert(holding(butelka_whiskey))
    ; true ).
wysun_niebieska :-
    i_am_at(salon),
    holding(butelka_whiskey), !,
    odejmij_czas(1),
    ( gra_aktywna ->
        write('Za niebieska ksiazka jest puste miejsce - juz zabrales whiskey.'), nl
    ; true ).
wysun_niebieska :- write('Nie mozesz tego tutaj zrobic.'), nl.

/* --- BIURO KSIECIA: czytanie ksiazki --- */

czytaj_ksiazke :-
    i_am_at(biuro_ksiecia), !,
    write('Jedna z ksiazek na biurku ksiecia nosi tytul "Learn Prolog Now!"'), nl,
    write('Zanurzasz sie w lekturze. Jest to doprawdy interesujaca ksiazka.'), nl,
    write('Jej lektura tak cie wciagnela, ze spedziles nad nia naprawde'), nl,
    write('DUZO czasu...'), nl,
    odejmij_czas(20).
czytaj_ksiazke :- write('Nie mozesz tego tutaj zrobic.'), nl.

/* --- SYPIALNIA KSIECIA: zmierz sie --- */

zmierz_sie :-
    i_am_at(sypialnia_ksiecia),
    \+ ksiaze_spi, !,
    nl, linia,
    write('Wychodzisz z cienia i stajesz naprzeciw ksiecia.'), nl,
    write('"A wiec mamy intruza!" - ryczy ksiaze, unoszac miecz.'), nl,
    write('Zanim zdazysz mrugnac, ksiaze wykonuje perfekcyjne ciecie.'), nl,
    write('Ostatnie co widzisz, to blask stali i podloge zblizajaca sie'), nl,
    write('do twoich oczu...'), nl,
    linia, nl,
    write('Ksiaze bez problemu dekapituje bohatera. Koniec gry.'), nl,
    koniec_gry.
zmierz_sie :-
    i_am_at(sypialnia_ksiecia),
    ksiaze_spi, !,
    write('Ksiaze spi twardo. Nie ma z kim walczyc.'), nl.
zmierz_sie :- write('Nie mozesz tego tutaj zrobic.'), nl.

/* --- SYPIALNIA KSIECIA: tajne przejscie --- */

uzyj_przejscia :-
    i_am_at(sypialnia_ksiecia),
    tajne_przejscie_odkryte,
    holding(krysztalowa_kula), !,
    nl, linia,
    write('*****************************************************'), nl,
    write('*                   WYGRANA!                        *'), nl,
    write('*****************************************************'), nl,
    linia, nl,
    write('Wsuwasz sie w ciemny otwor tajnego przejscia. Waski korytarz'), nl,
    write('wiedzie kretą drogą przez grubość murów, az w końcu uderza cie'), nl,
    write('w twarz zimne nocne powietrze. Wychodzisz za murem zamku,'), nl,
    write('wprost w cien przybramnych zarośli.'), nl, nl,
    write('Reginald prostuje sie, poprawia plaszcz i bez pospiéchu odchodzi'), nl,
    write('w mrok Averheim. Krysztalowa kula mieni sie delikatnie pod tkaniną.'), nl,
    write('Nikt go nie widzial. Nikt nigdy sie nie dowie.'), nl,
    write('Zlecenie wykonane. Czeka cie sowita nagroda.'), nl, nl,
    czas_pozostaly(T),
    write('Pozostaly czas: '), write(T), write(' minut.'), nl, nl,
    write('Gratulacje! Ukonczyles gre "Krysztalowa Kula"!'), nl,
    linia, nl,
    koniec_gry.

uzyj_przejscia :-
    i_am_at(sypialnia_ksiecia),
    tajne_przejscie_odkryte,
    \+ holding(krysztalowa_kula), !,
    write('Zaglądasz w ciemny otwor przejscia... i cofasz sie.'), nl,
    write('Nie po to ryzykowales glowe, zeby uciec z pustymi rekami.'), nl,
    write('Najpierw znajdz krysztalowa kule. Zlecenia sie nie porzuca.'), nl.

uzyj_przejscia :-
    write('Nie ma tu zadnego tajnego przejscia. A przynajmniej jeszcze go nie znalazles.'), nl.

/* --- KWATERY RODZINY: kolysanka --- */

kolysanka :-
    i_am_at(kwatery_rodziny),
    psy_uspokojone,
    przeszukano(kwatery_rodziny), !,
    odejmij_czas(3),
    ( gra_aktywna ->
        write('Spiewasz cicha kolysanke spiacym dzieciom ksiecia.'), nl,
        write('Wydaje sie, ze usmiechaja sie przez sen. Milutkie.'), nl,
        write('Niestety straciles troche czasu.'), nl
    ; true ).
kolysanka :- write('Nie mozesz tego tutaj zrobic.'), nl.

/* --- ASTROLABIUM: badanie planet --- */

zbadaj_merkurego :-
    i_am_at(astrolabium), !,
    odejmij_czas(2),
    ( gra_aktywna ->
        write('Po dokladnej analizie dochodzisz do wniosku, ze jest to jedynie'), nl,
        write('duza metalowa kula.'), nl
    ; true ).
zbadaj_merkurego :- write('Nie mozesz tego tutaj zrobic.'), nl.

zbadaj_wenus :-
    i_am_at(astrolabium), !,
    odejmij_czas(2),
    ( gra_aktywna ->
        write('Po dokladnej analizie dochodzisz do wniosku, ze jest to jedynie'), nl,
        write('duza metalowa kula.'), nl
    ; true ).
zbadaj_wenus :- write('Nie mozesz tego tutaj zrobic.'), nl.

zbadaj_ziemie :-
    i_am_at(astrolabium), !,
    odejmij_czas(2),
    ( gra_aktywna ->
        write('Po dokladnej analizie dochodzisz do wniosku, ze jest to jedynie'), nl,
        write('duza metalowa kula.'), nl
    ; true ).
zbadaj_ziemie :- write('Nie mozesz tego tutaj zrobic.'), nl.

zbadaj_marsa :-
    i_am_at(astrolabium), !,
    odejmij_czas(2),
    ( gra_aktywna ->
        write('Po dokladnej analizie dochodzisz do wniosku, ze jest to jedynie'), nl,
        write('duza metalowa kula.'), nl
    ; true ).
zbadaj_marsa :- write('Nie mozesz tego tutaj zrobic.'), nl.

zbadaj_jowisza :-
    i_am_at(astrolabium), !,
    odejmij_czas(2),
    ( gra_aktywna ->
        write('Po dokladnej analizie dochodzisz do wniosku, ze jest to jedynie'), nl,
        write('duza metalowa kula.'), nl
    ; true ).
zbadaj_jowisza :- write('Nie mozesz tego tutaj zrobic.'), nl.

zbadaj_saturna :-
    i_am_at(astrolabium), !,
    odejmij_czas(2),
    ( gra_aktywna ->
        write('Po dokladnej analizie dochodzisz do wniosku, ze jest to jedynie'), nl,
        write('duza metalowa kula.'), nl
    ; true ).
zbadaj_saturna :- write('Nie mozesz tego tutaj zrobic.'), nl.

zbadaj_urana :-
    i_am_at(astrolabium), !,
    odejmij_czas(2),
    ( gra_aktywna ->
        write('Po dokladnej analizie dochodzisz do wniosku, ze jest to jedynie'), nl,
        write('duza metalowa kula.'), nl
    ; true ).
zbadaj_urana :- write('Nie mozesz tego tutaj zrobic.'), nl.

zbadaj_neptuna :-
    i_am_at(astrolabium), !,
    odejmij_czas(2),
    ( gra_aktywna ->
        write('Po dokladnej analizie dochodzisz do wniosku, ze jest to jedynie'), nl,
        write('duza metalowa kula.'), nl
    ; true ).
zbadaj_neptuna :- write('Nie mozesz tego tutaj zrobic.'), nl.

zbadaj_ksiezyc :-
    i_am_at(astrolabium), !,
    nl, linia,
    write('Podczas inspekcji ksiezyc urywa sie ze statywu i spadajac powoduje'), nl,
    write('pekniecie w podlodze. Obserwujesz jedynie jak poczatkowa szczelina'), nl,
    write('rozrasta sie na caly pokoj. Nastepnie podloga zalamuje sie i spadasz'), nl,
    write('w dol. Upadek jest dla ciebie zabojczy.'), nl,
    linia, nl,
    write('Zginales po upadku z astrolabium.'), nl,
    koniec_gry.
zbadaj_ksiezyc :- write('Nie mozesz tego tutaj zrobic.'), nl.

zbadaj_slonce :-
    i_am_at(astrolabium), !,
    odejmij_czas(2),
    ( gra_aktywna ->
        ( kula_znaleziona ->
            write('Schowek w sloncu jest juz pusty - zabrales krysztalowa kule.'), nl
        ;
            write('Obmacujesz slonce i zdajesz sobie sprawe, ze nie jest ono idealnie'), nl,
            write('gladka kula, lecz posiada na sobie dwa przyciski. Kiedy je klikasz,'), nl,
            write('otwiera sie schowek, w ktorym znajduje sie ona - krysztalowa kula!'), nl, nl,
            write('*** ZNALAZLES KRYSZTALOWA KULE! ***'), nl, nl,
            write('Blyszczaca sfera mniej wiecej wielkosci zacisniecej piesci mieni sie'), nl,
            write('w swietle ksiezyca tysiacem barw. Znalazles wreszcie obiekt swoich'), nl,
            write('poszukiwan. Teraz jedyne co pozostalo to wydostanie sie z zamku!'), nl,
            assert(holding(krysztalowa_kula)),
            assert(kula_znaleziona)
        )
    ; true ).
zbadaj_slonce :- write('Nie mozesz tego tutaj zrobic.'), nl.

/* ZDARZENIE KWATERY STRAZY */

zdarzenie_kwatery_strazy :-
    nl, linia,
    nazwa_pokoju(kwatery_strazy), nl, linia,
    opisz(kwatery_strazy), nl,
    assert(straze_zaalarmowane),
    ( holding(bomba_dymna) ->
        nl, write('> '), flush_output,
        read(Akcja),
        ( Akcja = uzyj(bomba_dymna) ->
            write('Rzucasz bombe dymna! Gesty dym wypelnia pomieszczenie!'), nl,
            write('W zamieszaniu udaje ci sie uciec!'), nl,
            retract(holding(bomba_dymna)),
            retract(i_am_at(kwatery_strazy)),
            assert(i_am_at(kuchnia)),
            nl,
            write('Dokad uciekasz?'), nl,
            write('  idz(kwatery_sluzby).'), nl,
            write('  idz(sala_biesiadna).'), nl
        ;
            write('Nie zdazyles zareagowac! Straze cie pojmaly!'), nl,
            koniec_gry
        )
    ;
        write('Nie masz niczego, czym moglbys sie uratowac!'), nl,
        write('Straze cie pojmaly!'), nl,
        koniec_gry
    ).

/* ROZMOWA Z KSIEZNICZKA */

pokaz_dialog(0) :-
    write('Widzisz przed soba mloda kobiete w eleganckiej sukni balowej.'), nl,
    write('Ma zaczerwienione od placzu oczy i rozmazany tusz na policzkach.'), nl,
    write('Siedzi skulona na schodkach estrady, nie zauwazajac cie.'), nl, nl,
    write('Wybierz opcje dialogowa:'), nl,
    write('  odpowiedz(1). - "Wszystko w porzadku? Czemu placzesz?"'), nl,
    write('  odpowiedz(2). - "Dobry wieczor. Nie spodziewalem sie tu nikogo."'), nl,
    write('  odpowiedz(3). - "Przepraszam, ze przeszkadzam..."'), nl.

pokaz_dialog(1) :-
    write('"Wiesz, dzisiejszy bal mial byc najwazniejszym wydarzeniem sezonu.'), nl,
    write('Przyjechala cala okoliczna szlachta, orkiestra grala do bialego rana...'), nl,
    write('A ja spedzilam caly wieczor pod sciana, bo nikt - absolutnie nikt -'), nl,
    write('nie chcial ze mna zatanczyc. Wszyscy maja mojego ojca za szalenca,'), nl,
    write('a ja jestem dla nich corka szalenca. Wiec trzymaja sie z daleka,'), nl,
    write('jakby szalenstwo bylo zarazliwe."'), nl, nl,
    write('Wybierz opcje:'), nl,
    write('  odpowiedz(1). - "Dlaczego uwazaja twojego ojca za szalenca?"'), nl,
    write('  odpowiedz(2). - "To rzeczywiscie paskudna sytuacja..."'), nl,
    write('  odpowiedz(3). - "W takim razie - moge prosic do tanca?"'), nl.

pokaz_dialog(2) :-
    write('"Jestem Aleksandra, corka ksiecia Leitdorfa, pana tego zamku.'), nl,
    write('A ty? Zreszta, niewazne. I tak milo, ze ktos w ogole ze mna'), nl,
    write('rozmawia."'), nl, nl,
    retract(rozmowa_stan(_)),
    assert(rozmowa_stan(1)),
    pokaz_dialog(1).

pokaz_dialog(3) :-
    write('"Naprawde? Chcesz ze mna zatanczyc?"'), nl,
    write('Jej oczy rozjasniaja sie po raz pierwszy tego wieczoru.'), nl,
    write('"To... to byloby cudowne! A jaki taniec proponujesz?"'), nl, nl,
    write('Wybierz taniec:'), nl,
    write('  odpowiedz(1). - Carolle'), nl,
    write('  odpowiedz(2). - Walca'), nl,
    write('  odpowiedz(3). - Pavane'), nl,
    write('  odpowiedz(4). - Saltarello'), nl.

pokaz_dialog(4) :-
    write('Zaczynacie tanczyc. Wasze kroki odbijaja sie echem w pustej sali.'), nl,
    write('Aleksandra usmiecha sie - pierwszy raz tego wieczoru naprawde'), nl,
    write('szczerze. Przez okna wpada blask ksiezyca, oswietlajac parkiet.'), nl, nl,
    write('Wybierz temat rozmowy:'), nl,
    write('  odpowiedz(1). - "Piekna suknia. Pasuje do ciebie."'), nl,
    write('  odpowiedz(2). - "Swietnie tanczysz."'), nl,
    write('  odpowiedz(3). - "Cicha noc dzisiaj, prawda?"'), nl.

odpowiedz(_) :-
    \+ rozmowa_aktywna,
    write('Nie prowadzisz teraz zadnej rozmowy.'), nl, !.

/* Stan 0: pierwszy wybor */
odpowiedz(1) :-
    rozmowa_stan(0), !,
    retract(rozmowa_stan(0)),
    nl,
    write('Kobieta podnosi na ciebie zalzawione oczy.'), nl,
    write('"Prosze, zostaw mnie. Nie chce wspolczucia od obcych."'), nl,
    write('Odwraca sie plecami. Wyraznie nie ma ochoty na rozmowe.'), nl, nl,
    write('[Rozmowa sie zakonczyla]'), nl,
    zakonczyc_rozmowe.

odpowiedz(2) :-
    rozmowa_stan(0), !,
    retract(rozmowa_stan(0)),
    assert(rozmowa_stan(2)),
    nl,
    write('"Ja... ja tez sie nie spodziewalam, ze tu jeszcze bede o tej porze.'), nl,
    write('Goscie dawno sie rozjechali, a ja zostalam, bo... coz, nikt nie'), nl,
    write('raczyl ze mna zatanczyc chocby jednego tanca. Na dodatek kon,'), nl,
    write('na ktorym przyjechalam, wystraszyl sie psow ojca i uciekl."'), nl, nl,
    pokaz_dialog(2).

odpowiedz(3) :-
    rozmowa_stan(0), !,
    retract(rozmowa_stan(0)),
    assert(rozmowa_stan(1)),
    nl,
    write('Kobieta ociera lzy i prostuje sie z godnoscia.'), nl,
    write('"Nie, nie przeszkadzasz. Wlasciwie to milo spotkac kogos,'), nl,
    write('kto nie ucieka na moj widok. Jestem Aleksandra."'), nl, nl,
    pokaz_dialog(1).

/* Stan 1: po przedstawieniu sie / kontynuacja */
odpowiedz(1) :-
    rozmowa_stan(1), !,
    retract(rozmowa_stan(1)),
    nl,
    write('Twarz Aleksandry tezeje.'), nl,
    write('"Wiesz co? Nie chce o nim gadac. Im wiecej o tym mowie,'), nl,
    write('tym bardziej sie nakrecam. Wybacz, ale chyba chce juz'), nl,
    write('po prostu zostac sama."'), nl, nl,
    write('[Rozmowa sie zakonczyla]'), nl,
    zakonczyc_rozmowe.

odpowiedz(2) :-
    rozmowa_stan(1), !,
    retract(rozmowa_stan(1)),
    assert(rozmowa_stan(1)),
    nl,
    write('"Paskudna to malo powiedziane." Aleksandra kreci glowa z gorycza.'), nl, nl,
    write('"Moj ojciec... on kiedys byl normalnym wladca. Ale odkad zdobyl'), nl,
    write('te swoja krysztalowa kule, kompletnie mu odbilo. Zamknal sie'), nl,
    write('w astrolabium na szczycie zamku i dniami gapi sie w te sfere,'), nl,
    write('mamroczac cos o ukrytej mocy slonca i sekretach wszechswiata.'), nl,
    write('Na balu, zamiast rozmawiac o polityce jak przystoi szlachcicowi,'), nl,
    write('znow zaczal prawić kazania o tej kuli. Goscie pili, smiali sie'), nl,
    write('za jego plecami... az w koncu ktos nie wytrzymal i mu to powiedzial.'), nl,
    write('Ojciec wpadl w szal - pewnie teraz albo cwiczy fechtunek na kukle,'), nl,
    write('zeby sie rozladowac, albo zapil zlosc whiskey i spi tak twardo,'), nl,
    write('ze nawet jego psy by go nie obudzily."'), nl, nl,
    write('Wybierz opcje:'), nl,
    write('  odpowiedz(1). - "Dlaczego uwazaja twojego ojca za szalenca?"'), nl,
    write('  odpowiedz(2). - "To rzeczywiscie paskudna sytuacja..."'), nl,
    write('  odpowiedz(3). - "W takim razie - moge prosic do tanca?"'), nl.

odpowiedz(3) :-
    rozmowa_stan(1), !,
    retract(rozmowa_stan(1)),
    assert(rozmowa_stan(3)),
    nl,
    pokaz_dialog(3).

/* Stan 2: kim jestes - przekierowanie */
/* Obsluzono wyzej w pokaz_dialog(2) */

/* Stan 3: wybor tanca */
odpowiedz(1) :-
    rozmowa_stan(3), !,
    nl,
    write('"Carolle? We dwojke? To taniec grupowy, wygladalibysmy'), nl,
    write('dosc absurdalnie. Moze cos innego?"'), nl, nl,
    pokaz_dialog(3).

odpowiedz(2) :-
    rozmowa_stan(3), !,
    retract(rozmowa_stan(3)),
    assert(rozmowa_stan(4)),
    nl,
    write('Aleksandra z wdziekiem podaje ci dlon.'), nl,
    write('Zaczynacie krecic sie w walcu po pustym parkiecie...'), nl, nl,
    pokaz_dialog(4).

odpowiedz(3) :-
    rozmowa_stan(3), !,
    retract(rozmowa_stan(3)),
    assert(rozmowa_stan(4)),
    nl,
    write('Aleksandra dyga z gracja i podaje ci reke.'), nl,
    write('Zaczynacie tanczyc pavane - powoli, dostojnie, po pustej sali...'), nl, nl,
    pokaz_dialog(4).

odpowiedz(4) :-
    rozmowa_stan(3), !,
    nl,
    write('"Saltarello?!" Aleksandra patrzy na ciebie z niedowierzaniem.'), nl,
    write('"To wiejski skoczek, nie taniec dla dworu! Chyba jednak'), nl,
    write('nie jestes stad..."'), nl,
    write('Obrazona Aleksandra odwraca sie i odchodzi w glab sali.'), nl, nl,
    write('[Rozmowa sie zakonczyla]'), nl,
    zakonczyc_rozmowe.

/* Stan 4: rozmowa podczas tanca */
odpowiedz(1) :-
    rozmowa_stan(4), !,
    nl,
    write('"Dziekuje." Aleksandra usmiecha sie z nuta smutku.'), nl,
    write('"Dostalam ja od matki. Mialam do niej pasujacy naszyjnik'), nl,
    write('z herbem naszego rodu - wiesz, zlote slonce na blekitnym tle.'), nl,
    write('Gdzies go zgubilam i strasznie zaluje. Byl misternie wykonany,'), nl,
    write('takie male sloneczko... Chyba wlasnie od tego herbu moj ojciec'), nl,
    write('ma te swoja obsesje na punkcie slonca."'), nl, nl,
    write('Tanczycie razem jeszcze przez dluzsza chwile...'), nl,
    write('[Rozmowa sie zakonczyla]'), nl,
    zakonczyc_rozmowe.

odpowiedz(2) :-
    rozmowa_stan(4), !,
    nl,
    write('"Naprawde? Dziekuje. Tanca uczono mnie od malego - chyba jedyne,'), nl,
    write('w czym corka ksiecia mogla sie wykazac. To i szydelkowanie."'), nl,
    write('Smieje sie cicho i krecicie sie dalej po parkiecie.'), nl, nl,
    write('Tanczycie razem jeszcze przez dluzsza chwile...'), nl,
    write('[Rozmowa sie zakonczyla]'), nl,
    zakonczyc_rozmowe.

odpowiedz(3) :-
    rozmowa_stan(4), !,
    nl,
    write('"Prawda?" Aleksandra rozglada sie po sali z zamysleniem.'), nl,
    write('"Dziwnie cicho jak na te pore. Zwykle psy ojca ujadaja na cale'), nl,
    write('gardlo az do switu. A dzis nawet one odpuscily. Tylko ten'), nl,
    write('blask ksiezyca i my dwoje na parkiecie. Chyba najpiekniejszy'), nl,
    write('moment tego okropnego wieczoru."'), nl, nl,
    write('Tanczycie razem jeszcze przez dluzsza chwile...'), nl,
    write('[Rozmowa sie zakonczyla]'), nl,
    zakonczyc_rozmowe.

odpowiedz(_) :-
    write('Nieprawidlowa opcja. Sprobuj ponownie.'), nl.

zakonczyc_rozmowe :-
    retractall(rozmowa_stan(_)),
    retract(rozmowa_aktywna).

/* WYGRANA */

wygrana :-
    nl,
    linia,
    write('*****************************************************'), nl,
    write('*                   WYGRANA!                        *'), nl,
    write('*****************************************************'), nl,
    linia, nl,
    write('Udalo ci sie! Z krysztalowa kula bezpiecznie schowana pod plaszczem'), nl,
    write('wymykasz sie z zamku w ciemnosc nocy. Averheim spi, nie wiedzac'), nl,
    write('ze wlasnie dokonano jednego z najsmielszych wlaman w historii.'), nl, nl,
    write('Reginald znika w mroku uliczek, a krysztalowa kula mieni sie'), nl,
    write('delikatnie w swietle ostatnich gwiazd. Zlecenie wykonane.'), nl,
    write('Czeka cie sowita nagroda.'), nl, nl,
    czas_pozostaly(T),
    write('Pozostaly czas: '), write(T), write(' minut.'), nl, nl,
    write('Gratulacje! Ukonczyles gre "Krysztalowa Kula"!'), nl,
    linia, nl,
    koniec_gry.

/* Wygrana: ucieczka przez wieze */
wyjdz_oknem :-
    i_am_at(szczyt_wiezy),
    holding(krysztalowa_kula), !,
    nl,
    linia,
    write('*****************************************************'), nl,
    write('*                   WYGRANA!                        *'), nl,
    write('*****************************************************'), nl,
    linia, nl,
    write('Wychodzisz przez okno, tym samym ktorym wszedlles. Z krysztalowa'), nl,
    write('kula bezpiecznie schowana pod plaszczem, zeskakujesz na dach'), nl,
    write('sasiedniej budowli i wymykasz sie w ciemnosc nocy.'), nl, nl,
    write('Reginald znika w mroku uliczek Averheim, a krysztalowa kula'), nl,
    write('mieni sie delikatnie w swietle ostatnich gwiazd.'), nl,
    write('Zlecenie wykonane. Czeka cie sowita nagroda.'), nl, nl,
    czas_pozostaly(T),
    write('Pozostaly czas: '), write(T), write(' minut.'), nl, nl,
    write('Gratulacje! Ukonczyles gre "Krysztalowa Kula"!'), nl,
    linia, nl,
    koniec_gry.

wyjdz_oknem :-
    i_am_at(szczyt_wiezy),
    \+ holding(krysztalowa_kula), !,
    write('Mozesz wyjsc oknem, ale nie masz jeszcze krysztalowej kuli!'), nl,
    write('Nie mozesz wrocic z pustymi rekami.'), nl.

wyjdz_oknem :-
    write('Nie jestes na szczycie wiezy.'), nl.

/* KONIEC GRY */

koniec_gry :-
    retract(gra_aktywna),
    nl,
    write('========================================'), nl,
    write('  Gra zakonczyla sie.'), nl,
    write('  Wpisz "start." aby zagrac ponownie.'), nl,
    write('  Wpisz "halt." aby zakonczyc Prolog.'), nl,
    write('========================================'), nl.

/* SPRAWDZENIE CZASU */

czas :-
    ( tutorial_ukonczony ->
        czas_pozostaly(T),
        write(' Pozostaly czas: '), write(T), write(' min')
    ;
        write(' Pozostaly czas: ???')
    ),
    nl.

/* LINIA */

linia :- write('========================================'), nl.

/* INSTRUKCJE */

instrukcje :-
    nl, linia,
    write('INSTRUKCJE GRY - KRYSZTALOWA KULA'), nl,
    linia, nl,
    write('PODSTAWOWE KOMENDY:'), nl,
    write('  start.              - Rozpocznij gre od nowa'), nl,
    write('  rozejrzyj_sie.      - Rozejrzyj sie w pomieszczeniu'), nl,
    write('  przeszukaj.         - Przeszukaj pomieszczenie'), nl,
    write('  ekwipunek.          - Pokaz zawartosc ekwipunku'), nl,
    write('  czas.               - Sprawdz pozostaly czas'), nl,
    write('  instrukcje.         - Wyswietl te instrukcje'), nl, nl,
    write('PORUSZANIE SIE:'), nl,
    write('  idz(nazwa_pokoju).  - Przejdz do sasiedniego pokoju'), nl, nl,
    write('PRZEDMIOTY:'), nl,
    write('  uzyj(przedmiot).    - Uzyj przedmiotu z ekwipunku (0 min)'), nl, nl,
    write('AKCJE DODATKOWE:'), nl,
    write('  Rozne akcje dostepne w poszczegolnych pokojach.'), nl,
    write('  Uzyj "rozejrzyj_sie." aby zobaczyc dostepne opcje.'), nl, nl,
    write('UWAGA: Kazde przejscie i przeszukanie kosztuje czas!'), nl,
    write('Przedmioty uzywane sa za darmo czasowo.'), nl,
    linia, nl.

/* WPROWADZENIE */

wprowadzenie :-
    nl,
    linia,
    write('   K R Y S Z T A L O W A   K U L A'), nl,
    write('   ==============================='), nl,
    linia, nl,
    write('Nazywasz sie Reginald, jestes profesjonalnym wlamywaczem i zlodziejem.'), nl,
    write('Akurat tej ciemnej nocy znajdujesz sie w sercu miasta Averheim.'), nl,
    write('Tutaj wlasnie miesci sie siedziba ksiecia elektora Mariusza Leitdorfa,'), nl,
    write('z ktorym zwiazane jest twoje najnowsze zlecenie.'), nl, nl,
    write('Masz za zadanie znalezc drogocenny przedmiot, a nastepnie wyniesc go'), nl,
    write('z zamku ksiecia niezauwazony. Rozchodzi sie o krysztalowa kule -'), nl,
    write('blyszczaca sfere mniej wiecej wielkosci zacisnietej piesci.'), nl,
    write('Ksiaze trzyma ja blisko siebie w czesci zamku zarezerwowanej'), nl,
    write('dla jego prywatnych kwater.'), nl, nl,
    write('Wlamujesz sie w srodku nocy, kiedy wiekszosc sluzby i mieszkancow'), nl,
    write('powinna spac. Niedlugo jednak zapieje pierwszy kogut i misja'), nl,
    write('skonczy sie niepowodzeniem. Spiesz sie, a czeka cie sowita nagroda.'), nl, nl,
    write('Powodzenia...'), nl, nl,
    linia,
    write('Twoj ekwipunek:'), nl,
    write('  - Lom'), nl,
    write('  - Sztylet'), nl,
    write('  - Bomba dymna (jednorazowa)'), nl,
    write('  - Swieczka'), nl,
    linia, nl.

/* START GRY */

start :-
    inicjalizuj,
    wprowadzenie,
    instrukcje,
    rozejrzyj_sie.

/* OBSLUGA SZAMBELANA */

blokada_szambelana :-
    szambelan_obudzony,
    write('Szambelan krzyczy po pomoc! Musisz natychmiast zareagowac!'), nl,
    write('Uzyj: uzyj(sztylet). / uzyj(bomba_dymna). / uzyj(lina).'), nl,
    write('Lub jesli nie masz zadnego z tych przedmiotow...'), nl, nl,
    write('Straze przybiegaja na krzyk szambelana! Zostajesz pojmany!'), nl,
    koniec_gry.

/* Przechwytywanie prob ignorowania szambelana */
:- discontiguous zabezpieczenie_szambelan/0.

/* WIADOMOSC POWITALNA */

:- nl,
   write('========================================'), nl,
   write('  KRYSZTALOWA KULA'), nl,
   write('  PARP 26L. Maciej Boguslawski, Hubert Kaczynski, Bartosz Zelazko'), nl,
   write('========================================'), nl,
   write('  Wpisz "start." aby rozpoczac gre.'), nl,
   write('========================================'), nl, nl.