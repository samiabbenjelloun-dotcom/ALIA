:- begin_tests(tests_dames_plateau).

:- consult(plateau).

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

test( pions_sur_bonnes_lignes) :-
    plateau_initial(Plateau),
    verifier_lignes_initiales(Plateau, 1).

test(centre_vide) :-
    plateau_initial(Plateau),
    Plateau = [_, _, _, _, Ligne5, Ligne6|_],
    verifier_cases_attendues(Ligne5, 5, 1, case_vide),
    verifier_cases_attendues(Ligne6, 6, 1, case_vide).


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


verifier_lignes_initiales([], _).
verifier_lignes_initiales([Ligne|Suite], NumeroLigne) :-
    ( NumeroLigne =< 4 ->
        verifier_cases_attendues(Ligne, NumeroLigne, 1, pion_noir)
    ; NumeroLigne >= 7 ->
        verifier_cases_attendues(Ligne, NumeroLigne, 1, pion_blanc)
    ;
        true
    ),
    LigneSuivante is NumeroLigne + 1,
    verifier_lignes_initiales(Suite, LigneSuivante).

verifier_cases_attendues([], _, _, _).
verifier_cases_attendues([Case|Cases], Ligne, Colonne, CaseAttendue) :-
    ( 0 is (Ligne + Colonne) mod 2 ->
        Case == CaseAttendue
    ;
        Case == case_claire
    ),
    ColonneSuivante is Colonne + 1,
    verifier_cases_attendues(Cases, Ligne, ColonneSuivante, CaseAttendue).


:- end_tests(tests_dames_plateau).
