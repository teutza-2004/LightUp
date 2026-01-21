:- dynamic detailed_mode_disabled/0.
:- dynamic debug_moves/0.
:- ensure_loaded('files.pl').

% ETAPA 1

%% TODO
% set_empty_board/2
% set_empty_board(+Size, -BoardOut)
% Leagă Board la o tablă de joc goală, cu latura de dimensiune Size.
% Vedeți Hints din enunț legat de posibilitățile de reprezentare.
set_empty_board(N, Board) :- set_board(N, N, Board).
    


% set_board/3
% set_board(+SizeRows, +SizeCols, -BoardOut)
% creaza o tabla cu dimensiunile SizeRows si SizeCols

% practic cu Rows iterez prin liniile matricei, in Cols tin minte dimensiunea matricei
set_board(0, _, []).
set_board(Rows, Cols, [Row|Board]) :-
    Rows > 0,
    NewRows is Rows - 1, 
    make_repeat_list('_', Cols, Row),
    set_board(NewRows, Cols, Board).


%% TODO, opțional
% set_pos/4
% set_pos(+BoardIn, +Pos, +Cell, -BoardOut)
% Aceasta este un predicat ajutător, opțional, care NU este testat
% și pe care nu este obligatoriu să îl implementați.
% Predicatul leagă BoardOut la o tablă identică cu BoardIn, dar care la
% poziția Pos conține informațiile date în Cell.
% Vedeți Hints din enunț legat de posibilitățile de reprezentare.
set_pos([Row|BoardRest], (0, Y), Cell, [OutRow|BoardRest]) :- % daca sunt la linia buna in matrice, setez pozitia
    set_list_index(Row, Y, Cell, OutRow).
set_pos([Row|BoardRest], (X, Y), Cell, [Row|NewBoard]) :- % iterez prin randuri, pana ajung la randul X
    X > 0,
    NewX is X - 1,
    set_pos(BoardRest, (NewX, Y), Cell, NewBoard).



%% TODO
% set_walls/3
% set_walls(+BoardIn, +Walls, -BoardOut)
% Leagă BoardOut la o tablă de joc care conține toate elementele din
% BoardIn, și de aceeași dimensiune, la care se adaugă toți pereții
% din Walls.
% Walls este o listă de perechi Poziție - Număr (e.g. (Pos, Number)),
% unde Number poate fi un număr sau valoarea ''.
% Pentru a ști dacă o valoare este număr, folosiți predicatul number/1.
% Puteți presupune că BoardIn este o tablă goală sau conține doar
% pereți, pe alte poziții decât cele specificate în Walls.
set_walls(Board, [], Board).
set_walls(Board, [(Pos, Number)|Rest], OutBoard) :- % iterez prin lista de perechi (Pos, Number)
    number(Number),
    set_pos(Board, Pos, Number, NewBoard), % daca am numar, setez valoarea respectiva
    set_walls(NewBoard, Rest, OutBoard).
set_walls(Board, [(Pos, Number)|Rest], OutBoard) :-
    \+ number(Number),
    set_pos(Board, Pos, '#', NewBoard), % daca nu am numar setez perete gol (caracterul '#')
    set_walls(NewBoard, Rest, OutBoard).
    



%% TODO
% get_board_size(+Board, -Size)
% Leagă Size la dimensiunea laturii tablei Board.
get_board_size([], 0).
get_board_size([_|Board], NewN) :-
    get_board_size(Board, N),
    NewN is N + 1.



%% TODO, opțional
% get_pos/3
% get_pos(+Board, +Pos, -Cell)
% Aceasta este un predicat ajutător, opțional, care NU este testat
% și pe care nu este obligatoriu să îl implementați.
% Predicatul leagă Cell la informația legată de poziția Pos, în
% tabla BoardIn.
% Vedeți Hints din enunț legat de posibilitățile de reprezentare.
get_pos(Board, (X, Y), Cell) :-
    nth0(X, Board, Row), % selectez linia X
    nth0(Y, Row, Cell). % selectez celula Y



%% TODO
% is_wall/2
% is_wall(+Board, +Pos)
% Întoarce adevărat dacă la poziția Pos din tabla Board este un perete
% (indiferent dacă este cu număr sau fără). Întoarce fals dacă la
% poziția pos nu este un perete.
is_wall(Board, Pos) :-
    get_pos(Board, Pos, Elem),
    (Elem == '#'; number(Elem)).



%% TODO
% is_free/2
% is_free(+Board, +Pos)
% Întoarce adevărat dacă poziția Pos din tabla Board este liberă (nu
% este perete și nu este deja o lumină acolo). Întoarce fals dacă
% poziția nu este în interiorul tablei, dacă este un perete sau dacă
% este o lumină (un bec).
is_free(Board, Pos) :-
    get_pos(Board, Pos, Elem),
    Elem == '_'.



%% TODO
% is_light/2
% is_light(+Board, +Pos)
% Întoarce adevărat dacă la poziția Pos din tabla Board este un bec (o
% lumină)
is_light(Board, Pos) :-
    get_pos(Board, Pos, Elem),
    Elem == '*'.



%% TODO
% get_number/3
% get_number(+Board, +Pos, -Number)
% Leagă Number la numărul de pe peretele de la poziția Pos pe tabla
% Board.
% Întoarce false dacă la poziția Pos nu este un perete.
% Întoarce false dacă la poziția Pos este un perete fără număr.
get_number(Board, Pos, Number) :- % verific daca la pozitia Pos am numar
    get_pos(Board, Pos, Elem),
    number(Elem),
    Number = Elem.



%% TODO
% add_light/3
% add_light(+BoardIn, +Pos, -BoardOut)
% Leagă BoardOut la o tablă identică cu BoardIn, doar că la poziția Pos
% se adaugă un bec (o lumină).
% Nu sunt necesare verificări aici dacă Pos este liberă sau dacă este o
% poziție legală pentru un bec.
add_light(Board, Pos, OutBoard) :-
    set_pos(Board, Pos, '*', OutBoard).



%% TODO
% is_pos/2
% is_pos(+Board, ?Pos)
% Dacă Pos este o variabilă legată la o pereche de coordonate, atunci
% predicatul întoarce adevărat dacă poziția este o poziție din
% interiorul hărții (X și Y sunt între 0 și Size - 1, inclusiv).
% Dacă Pos este o variabilă nelegată, atunci predicatul leagă Pos la o
% poziție validă de pe tablă. Soluții succesive vor lega Pos la toate
% pozițiile de pe tablă (Size * Size poziții).
% Hint: predicatul between/3 predefinit în prolog.
is_pos(Board, (X, Y)) :-
    get_board_size(Board, N),
    NewN is N - 1,
    between(0, NewN, X),
    between(0, NewN, Y).



%% TODO
% is_lit/2
% is_lit(+Board, +Pos)
% Întoarce adevărat dacă poziția Pos de pe tabla Board este luminată.
% O poziție Pos este luminată dacă se află pe acceași linie sau coloană
% cu un bec de pe hartă, și între Pos și bec nu se află niciun perete.
% Mai precis, nu există nicio poziție WP pe hartă, pe aceeași linie /
% coloană cu Pos și cu becul (două cazuri, aceeași linie și aceeași
% coloană), astfel încât poziția WP să fie între Pos și poziția becului,
% iar la poziția WP să fie un perete.
% Hint: predicatul sorted/4, din util.pl, și operatorul de
% negare din Prolog, \+
is_lit(Board, Pos) :-
    \+ is_wall(Board, Pos), % la pozitia Pos nu trebuie sa fie perete
    ( is_light(Board, Pos); % daca este bec, este deja luminat
      is_dir_lit(Board, s, Pos); % verific daca exista bec/perete la sud de pozitie
      is_dir_lit(Board, e, Pos); % verific daca exista bec/perete la est de pozitie
      is_dir_lit(Board, n, Pos); % verific daca exista bec/perete la nord de pozitie
      is_dir_lit(Board, w, Pos) % verific daca exista bec/perete la vest de pozitie
    ).


% is_dir_lit/3
% is_dir_lit(+Board, +Dir, +Pos)
is_dir_lit(Board, Dir, Pos) :-
    neighbor(Pos, Dir, NeighPos),
    is_pos(Board, NeighPos), % verific sa nu ies din matrice
    ( is_light(Board, NeighPos) -> true; % daca intalnesc bec, returnez true
      is_wall(Board, NeighPos) -> false; % daca intalnesc perete, returnez false
      is_dir_lit(Board, Dir, NeighPos) % daca nu am nici bec, nici perete, inaintez in matrice
    ).



% ETAPA 2

%% TODO
% get_lights_around_wall/3
% get_lights_around_wall(+Board, +Pos, -N)
%
% Leagă N la numărul de lumini din jurul peretelui de la poziția Pos
% (doar pe direcții ortogonale (nord, sud, est, vest).
%
% Hint: predicatele din prolog member/2, findall/3 și predicatele din
% utils.pl directions/1, neighbor/3
get_lights_around_wall(Board, Pos, N) :-    
    is_wall(Board, Pos),
    directions(Dirs),
    findall(
        Dir, 
        ( 
            member(Dir, Dirs), 
            neighbor(Pos, Dir, NeighPos),
            is_pos(Board, NeighPos), % verific sa nu ies din matrice
            is_light(Board, NeighPos) % verific daca am bec
        ),
        Res
    ), % selectez toate directiile valide ale tablei unde am bec
    length(Res, N). % numar cati din cei 4 vecini au becuri




%% TODO
% can_add_light/2
% can_add_light(+Board, +Pos)
%
% Întoarce adevărat dacă
% - poziția nu este un perete
% - poziția nu este deja luminată
% - pentru toți pereții aflați pe poziții vecine (ortogonal), numărul de
% pe perete, dacă există, este mai mare decât numărul de lumini deja
% aflate în jurul peretelui.
%
% Hint: forall/2, directions/1, neighbor/3
can_add_light(Board, Pos) :- 
    is_pos(Board, Pos),
    \+ is_wall(Board, Pos),
    \+ is_lit(Board, Pos),
    directions(Dirs),
    forall(
        (  
            member(Dir, Dirs), 
            neighbor(Pos, Dir, NeighPos),
            is_pos(Board, NeighPos), % verific sa nu ies din matrice
            get_number(Board, NeighPos, Number) % extrag numarul de pe perete, daca este
        ),
        (
            get_lights_around_wall(Board, NeighPos, N), % calculez cate becuri am in jurul peretelui
            Number > N % daca am mai putine becuri decat numarul de pe perete -> true
        )
    ).



%% TODO
% is_valid_solution/1
% is_valid_solution(Board)
%
% Întoarce adevărat dacă Board este o soluție validă a problemei.
% Trebuie verificate 3 elemente:
%
% 1) Toate pozițiile de pe tablă, care nu sunt pereți, sunt luminate.
% 2) Pentru toți pereții cu numere, pe pozițiile lor vecine ortogonal se
% află exact numărul necesar de lumini (nici mai mult, nici mai puțin).
% 3) Toate becurile sunt pe poziții care, dacă nu ar fi fost acel bec
% acolo, nu ar fi fost luminate.
is_valid_solution(Board) :- 
    is_all_lit(Board),
    is_wall_numbers(Board),
    is_valid_light(Board).

% (1)
% is_all_lit/1
% is_all_lit(Board)
is_all_lit(Board) :-
    forall(
        (
            is_pos(Board, Pos),
            \+ is_wall(Board, Pos)
        ),
        is_lit(Board, Pos)
    ).

% (2)
% is_wall_numbers/1
% is_wall_numbers(Board)
is_wall_numbers(Board) :-
    forall(
        (
            is_pos(Board, Pos),
            is_wall(Board, Pos),
            get_lights_around_wall(Board, Pos, N),
            get_number(Board, Pos, Number)
        ),
        Number = N
    ).

% (3)
% is_valid_light/1
% is_valid_light(Board)
is_valid_light(Board) :-
    forall(
        (
            is_pos(Board, Pos),
            is_light(Board, Pos),
            set_pos(Board, Pos, '_', NewBoard)
        ),
        \+ is_lit(NewBoard, Pos)
    ).





%% TODO
% solve/2
% solve(+Board, -Solution)
%
% Leagă Solution la o tablă cu aceeași pereți ca și Board, și cu lumini
% adăugate în așa fel încât Solution să fie o soluție a jocului
% (is_valid_solution să fie adevărat pentru Solution).
%
% Hint:
% - dacă Board este o tablă validă, atunci aceasta este soluția.
% - dacă găsesc o poziție (is_pos) în Board unde pot plasa o lumină, o
% plasez acolo și dau rezultatul unui nou apel de solve.
%
% Folosiți capacitatea generativă a lui is_pos, care să întoarcă
% posibile soluții de pe hartă la încercări succesive.
solve(Board, Board) :- is_valid_solution(Board), !.
solve(Board, Solution) :-
    is_pos(Board, Pos),
    can_add_light(Board, Pos),
    add_light(Board, Pos, NewBoard),
    solve(NewBoard, Solution).



%% TODO
% solve_plus/3
% solve_plus(+Board, -Solution, -Light_Order)
%
% La fel ca și solve/2, dar leagă Light_Order la o listă de poziții unde
% au fost plasate lumini pentru a rezolva tabla, în ordinea în care au
% fost adăugate (prima poziție din Light_Order este prima care a fost
% adăugată). Trebuie folosită o ordine optimă a adăugării, în scopul
% obținerii mai rapid a unei soluții. Astfel, la fiecare încercare de
% plasare a unei lumini se vor lua în considerare următoarele criterii:
%
% - Se vor plasa lumini în jurul pereților cu numere unde numărul de
% poziții disponibile vecine cu peretele, plus numărul de lumini deja
% plasate lângă perete, este egal cu numărul de pe perete (dac[ este
% pozitiv). În aceste cazuri, se pot plasa toate luminile în aceeași
% iterație. Luminile se vor plasa în jurul peretelui în ordinea
% direcțiilor din predicatul directions/1 din utils.pl. Puteși folosi
% ttaddlights/3 din testing.pl.
%
% - Se vor plasa lumini în spațiile de o celulă neluminată care nu are
% nicio altă poziție pe verticală sau pe orizontală unde ar putea fi
% pusă o lumină, care să lumineze celula.
%
% - În lipsa situațiilor de mai sus, se va plasa o lumină pe prima
% poziție disponibilă pentru o lumină, în ordinea specificată mai jos.
%
% Pentru fiecare dintre cele două criterii, dacă sunt mai multe situații
% pe tablă care îndeplinesc un criteriu, se va rezolva prima situația
% cea mai de sus, și cea mai din stânga.
solve_plus(_, _, _) :- false.



