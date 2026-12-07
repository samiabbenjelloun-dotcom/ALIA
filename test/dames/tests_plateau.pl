:- begin_tests(tests_dames_plateau).

:- consult('../../prolog/dames/plateau.pl').

test(plateau_de_dix_lignes_de_dix_cases) :-
    plateau_initial(Plateau),
    length(Plateau, 10),
    verifier_lignes_de_dix_cases(Plateau).

test(nombre_initial_de_pions) :-
    plateau_initial(Plateau),
    compter_pions(pion_blanc, Plateau, 20),
    compter_pions(pion_noir, Plateau, 20).

test(pions_sur_cases_jouables) :-
    plateau_initial(Plateau),
    verifier_lignes_jouables(Plateau, 1).

verifier_lignes_de_dix_cases([]).
verifier_lignes_de_dix_cases([Ligne|Lignes]) :-
    length(Ligne, 10),
    verifier_lignes_de_dix_cases(Lignes).

compter_pions(_, [], 0).
compter_pions(Pion, [Ligne|Lignes], Nombre) :-
    compter_cases(Pion, Ligne, NombreLigne),
    compter_pions(Pion, Lignes, NombreLignesSuivantes),
    Nombre is NombreLigne + NombreLignesSuivantes.

compter_cases(_, [], 0).
compter_cases(Pion, [Case|Cases], Nombre) :-
    compter_cases(Pion, Cases, NombreCasesSuivantes),
    ( Case == Pion ->
        Nombre is NombreCasesSuivantes + 1
    ;
        Nombre = NombreCasesSuivantes
    ).

verifier_lignes_jouables([], _).
verifier_lignes_jouables([Ligne|Lignes], NumeroLigne) :-
    verifier_cases_jouables(Ligne, NumeroLigne, 1),
    LigneSuivante is NumeroLigne + 1,
    verifier_lignes_jouables(Lignes, LigneSuivante).

verifier_cases_jouables([], _, _).
verifier_cases_jouables([Case|Cases], NumeroLigne, NumeroColonne) :-
    ( member(Case, [pion_blanc, pion_noir]) ->
        0 is (NumeroLigne + NumeroColonne) mod 2
    ;
        true
    ),
    ColonneSuivante is NumeroColonne + 1,
    verifier_cases_jouables(Cases, NumeroLigne, ColonneSuivante).

:- end_tests(tests_dames_plateau).
