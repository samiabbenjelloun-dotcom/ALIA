:- begin_tests(tests_dames_plateau).

:- consult('../../prolog/dames/regles.pl').
:- consult('../../prolog/dames/coup_utilisateur.pl').

test(plateau_de_cent_cases) :-
    plateau_initial(Plateau),
    taille_plateau(Taille),
    NombreCases is Taille * Taille,
    length(Plateau, NombreCases).

test(nombre_initial_de_pions) :-
    plateau_initial(Plateau),
    compter_pions(pion_blanc, Plateau, 20),
    compter_pions(pion_noir, Plateau, 20).

test(pions_sur_cases_jouables) :-
    plateau_initial(Plateau),
    verifier_cases_jouables(Plateau, 1).

test(pions_sur_les_bonnes_lignes) :-
    plateau_initial(Plateau),
    verifier_lignes_initiales(Plateau, 1).

test(centre_vide) :-
    plateau_initial(Plateau),
    verifier_rangee_centrale(Plateau, 5),
    verifier_rangee_centrale(Plateau, 6).

test(position_vers_notation) :-
    position_vers_case(position(7,3), 'C7'),
    position_vers_case(position(10,10), 'J10').

test(notation_vers_position) :-
    normaliser_saisie('C7-D6', coup(position(7,3), [position(6,4)])),
    normaliser_saisie('c7 e5 c3', coup(position(7,3),
                                      [position(5,5), position(3,3)])).

test(affichage_coup_en_notation) :-
    with_output_to(string(Texte),
                   afficher_coup_texte(coup(position(3,5),
                                            [position(5,3)]))),
    Texte == "E3-C5".

compter_pions(_, [], 0).
compter_pions(Pion, [Case|Cases], Nombre) :-
    compter_pions(Pion, Cases, NombreCasesSuivantes),
    ( Case == Pion ->
        Nombre is NombreCasesSuivantes + 1
    ;
        Nombre = NombreCasesSuivantes
    ).

verifier_cases_jouables([], _).
verifier_cases_jouables([Case|Cases], Indice) :-
    taille_plateau(Taille),
    NumeroLigne is ((Indice - 1) // Taille) + 1,
    NumeroColonne is ((Indice - 1) mod Taille) + 1,
    ( member(Case, [pion_blanc, pion_noir]) ->
        0 is (NumeroLigne + NumeroColonne) mod 2
    ;
        true
    ),
    IndiceSuivant is Indice + 1,
    verifier_cases_jouables(Cases, IndiceSuivant).

verifier_lignes_initiales([], _).
verifier_lignes_initiales([Case|Suite], Indice) :-
    taille_plateau(Taille),
    NumeroLigne is ((Indice - 1) // Taille) + 1,
    ( Case == pion_noir ->
        NumeroLigne =< 4
    ; Case == pion_blanc ->
        NumeroLigne >= 7
    ;
        true
    ),
    IndiceSuivant is Indice + 1,
    verifier_lignes_initiales(Suite, IndiceSuivant).

verifier_rangee_centrale(Plateau, Ligne) :-
    taille_plateau(Taille),
    verifier_cases_centrales(Plateau, Ligne, 1, Taille).

verifier_cases_centrales(_, _, Colonne, Taille) :-
    Colonne > Taille,
    !.
verifier_cases_centrales(Plateau, Ligne, Colonne, Taille) :-
    ( 0 is (Ligne + Colonne) mod 2 ->
        case_plateau(Plateau, position(Ligne, Colonne), case_vide)
    ;
        case_plateau(Plateau, position(Ligne, Colonne), case_claire)
    ),
    ColonneSuivante is Colonne + 1,
    verifier_cases_centrales(Plateau, Ligne, ColonneSuivante, Taille).

:- end_tests(tests_dames_plateau).
