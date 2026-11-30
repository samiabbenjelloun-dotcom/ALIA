:- begin_tests(tests_dames_plateau).

:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(plateau).

test(plateau_de_dix_lignes_de_dix_cases) :-
    plateau_initial(Plateau),
    length(Plateau, 10),
    maplist(ligne_de_dix_cases, Plateau).

test(nombre_initial_de_pions) :-
    plateau_initial(Plateau),
    append(Plateau, Cases),
    compter_cases(pion_blanc, Cases, 20),
    compter_cases(pion_noir, Cases, 20).

test(pions_sur_cases_jouables) :-
    plateau_initial(Plateau),
    forall(
        ( nth1(NumeroLigne, Plateau, Cases),
          nth1(NumeroColonne, Cases, Pion),
          memberchk(Pion, [pion_blanc, pion_noir])
        ),
        1 is (NumeroLigne + NumeroColonne) mod 2
    ).

ligne_de_dix_cases(Ligne) :-
    length(Ligne, 10).

compter_cases(Pion, Cases, Nombre) :-
    findall(Pion, member(Pion, Cases), Pions),
    length(Pions, Nombre).

:- end_tests(tests_dames_plateau).
