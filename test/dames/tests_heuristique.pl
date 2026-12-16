:- use_module(library(plunit)).
:- ensure_loaded('../../ia/dames/heuristique.pl').

:- begin_tests(heuristique).

% L'avancement compte les rangées depuis la ligne de départ de chaque camp.
test(avancement_blanc) :-
    avancement(blanc, 7, Rangees),
    assertion(Rangees =:= 3).

test(avancement_noir) :-
    avancement(noir, 4, Rangees),
    assertion(Rangees =:= 3).

% Le bonus de centre s'applique dans les lignes et colonnes 4 à 7.
test(bonus_centre_dans_la_zone) :-
    bonus_centre(5, 6, Bonus),
    assertion(Bonus =:= 5).

test(pas_de_bonus_centre_hors_zone) :-
    bonus_centre(3, 6, Bonus),
    assertion(Bonus =:= 0).

% Le bonus de base s'applique à un pion sur sa ligne de départ.
test(bonus_base_blanc) :-
    bonus_base(blanc, 10, Bonus),
    assertion(Bonus =:= 4).

test(bonus_base_noir) :-
    bonus_base(noir, 1, Bonus),
    assertion(Bonus =:= 4).

% Le bonus diagonal s'applique sur la grande diagonale.
test(bonus_diagonale) :-
    bonus_diagonale(5, 5, Bonus),
    assertion(Bonus =:= 10).

test(pas_de_bonus_hors_diagonale) :-
    bonus_diagonale(5, 6, Bonus),
    assertion(Bonus =:= 0).

% La valeur d'un pion tient compte de son avancement et de sa position.
test(valeur_pion_sur_sa_ligne_de_depart) :-
    valeur_piece(pion_blanc, blanc, 10, 1, Valeur),
    assertion(Valeur =:= 104).

test(valeur_pion_avance) :-
    valeur_piece(pion_noir, noir, 4, 1, Valeur),
    assertion(Valeur =:= 109).

% La valeur d'une dame tient compte de sa position.
test(valeur_dame_au_centre_sur_la_diagonale) :-
    valeur_piece(dame_blanche, blanc, 5, 5, Valeur),
    assertion(Valeur =:= 315).

test(valeur_dame_au_centre_hors_diagonale) :-
    valeur_piece(dame_blanche, blanc, 5, 6, Valeur),
    assertion(Valeur =:= 305).

:- end_tests(heuristique).
