:- begin_tests(tests_regles_dames).

:- consult('../../prolog/dames/regles.pl').

test(blancs_commencent_avec_neuf_coups) :-
    plateau_initial(Plateau),
    coups_legaux(Plateau, blanc, Coups),
    length(Coups, 9).

test(un_pion_blanc_ne_recule_pas_sans_prendre) :-
    plateau_avec_pieces([piece(pion_blanc, 4, 4)], Plateau),
    coups_legaux(Plateau, blanc, Coups),
    Coups == [
        coup(position(4, 4), [position(3, 3)]),
        coup(position(4, 4), [position(3, 5)])
    ].

test(une_dame_se_deplace_sur_toute_diagonale_libre) :-
    plateau_avec_pieces([piece(dame_blanche, 4, 4)], Plateau),
    coups_legaux(Plateau, blanc, Coups),
    length(Coups, 15),
    coup_identique(coup(position(4, 4), [position(1, 1)]), Coups),
    coup_identique(coup(position(4, 4), [position(10, 10)]), Coups).

test(une_prise_est_obligatoire) :-
    plateau_avec_pieces([
        piece(pion_blanc, 7, 3),
        piece(pion_noir, 6, 4)
    ], Plateau),
    coups_legaux(Plateau, blanc, Coups),
    Coups == [coup(position(7, 3), [position(5, 5)])].

test(la_prise_maximale_est_obligatoire) :-
    plateau_avec_pieces([
        piece(pion_blanc, 7, 3),
        piece(pion_noir, 6, 4),
        piece(pion_noir, 4, 6)
    ], Plateau),
    coups_legaux(Plateau, blanc, Coups),
    Coups == [coup(position(7, 3),
        [position(5, 5), position(3, 7)])].

test(le_nombre_maximal_de_prises_est_choisi_entre_les_pions) :-
    plateau_avec_pieces([
        piece(pion_blanc, 7, 3),
        piece(pion_blanc, 7, 7),
        piece(pion_noir, 6, 4),
        piece(pion_noir, 6, 8),
        piece(pion_noir, 4, 8)
    ], Plateau),
    coups_legaux(Plateau, blanc, Coups),
    Coups == [coup(position(7, 7),
        [position(5, 9), position(3, 7)])].

test(un_pion_peut_prendre_en_arriere) :-
    plateau_avec_pieces([
        piece(pion_noir, 4, 4),
        piece(pion_blanc, 3, 3)
    ], Plateau),
    coups_legaux(Plateau, noir, Coups),
    Coups == [coup(position(4, 4), [position(2, 2)])].

test(une_dame_peut_prendre_a_distance) :-
    plateau_avec_pieces([
        piece(dame_blanche, 2, 2),
        piece(pion_noir, 5, 5)
    ], Plateau),
    coups_legaux(Plateau, blanc, Coups),
    length(Coups, 5),
    member(coup(position(2, 2), [position(10, 10)]), Coups).

test(un_pion_blanc_arrive_en_dame) :-
    plateau_avec_pieces([piece(pion_blanc, 2, 2)], Plateau),
    appliquer_coup(Plateau,
        coup(position(2, 2), [position(1, 1)]), NouveauPlateau),
    case_plateau(NouveauPlateau, position(1, 1), dame_blanche).

test(les_pieces_prises_sont_retirees_apres_le_coup) :-
    plateau_avec_pieces([
        piece(pion_blanc, 7, 3),
        piece(pion_noir, 6, 4),
        piece(pion_noir, 4, 6)
    ], Plateau),
    appliquer_coup(Plateau,
        coup(position(7, 3), [position(5, 5), position(3, 7)]),
        NouveauPlateau),
    case_plateau(NouveauPlateau, position(6, 4), case_vide),
    case_plateau(NouveauPlateau, position(4, 6), case_vide),
    case_plateau(NouveauPlateau, position(3, 7), pion_blanc).

test(un_deplacement_simple_ne_retire_pas_une_piece_plus_loin) :-
    plateau_avec_pieces([
        piece(pion_blanc, 7, 3),
        piece(pion_noir, 5, 5)
    ], Plateau),
    appliquer_coup(Plateau,
        coup(position(7, 3), [position(6, 4)]), NouveauPlateau),
    case_plateau(NouveauPlateau, position(5, 5), pion_noir),
    case_plateau(NouveauPlateau, position(6, 4), pion_blanc).

plateau_avec_pieces(Pieces, Plateau) :-
    plateau_initial(PlateauInitial),
    vider_plateau(PlateauInitial, PlateauVide),
    placer_pieces(Pieces, PlateauVide, Plateau).

vider_plateau([], []).
vider_plateau([Cases|Suite], [NouvellesCases|NouvelleSuite]) :-
    vider_cases(Cases, NouvellesCases),
    vider_plateau(Suite, NouvelleSuite).

vider_cases([], []).
vider_cases([Case|Suite], [NouvelleCase|NouvellesCases]) :-
    vider_case(Case, NouvelleCase),
    vider_cases(Suite, NouvellesCases).

vider_case(case_claire, case_claire) :- !.
vider_case(_, case_vide).

placer_pieces([], Plateau, Plateau).
placer_pieces([piece(Piece, Ligne, Colonne)|Suite], Plateau, NouveauPlateau) :-
    modifier_case(Plateau, position(Ligne, Colonne), Piece, PlateauSuivant),
    placer_pieces(Suite, PlateauSuivant, NouveauPlateau).

:- end_tests(tests_regles_dames).
