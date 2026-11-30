:- begin_tests(tests_ia_aleatoire).

:- consult(plateau).
:- consult(ia_aleatoire).

test(choisit_un_coup_legal_du_plateau_initial) :-
    plateau_initial(Plateau),
    coups_legaux(Plateau, blanc, CoupsLegaux),
    ia_aleatoire(Plateau, Coup, blanc),
    memberchk(Coup, CoupsLegaux).

test(jouer_aleatoire_applique_le_coup_au_nouveau_plateau) :-
    plateau_initial(Plateau),
    jouer_aleatoire(Plateau, blanc, coup(Origine, [Destination], []), NouveauPlateau),
    case_a(Plateau, Origine, pion_blanc),
    case_a(NouveauPlateau, Origine, case_vide),
    case_a(NouveauPlateau, Destination, pion_blanc),
    Plateau \== NouveauPlateau.

test(force_une_prise_et_retourne_les_coordonnees_valides) :-
    plateau_de_test([pos(4, 3)], [pos(5, 4)], Plateau),
    coups_legaux(Plateau, blanc, [Coup]),
    Coup == coup(pos(4, 3), [pos(6, 5)], [pos(5, 4)]).

test(appliquer_coup_enleve_les_pieces_capturees) :-
    plateau_de_test([pos(4, 3)], [pos(5, 4)], Plateau),
    coups_legaux(Plateau, blanc, [Coup]),
    appliquer_coup(Plateau, Coup, NouveauPlateau, blanc),
    case_a(NouveauPlateau, pos(4, 3), case_vide),
    case_a(NouveauPlateau, pos(5, 4), case_vide),
    case_a(NouveauPlateau, pos(6, 5), pion_blanc).

test(les_pions_noirs_peuvent_aussi_prendre) :-
    plateau_de_test([pos(5, 4)], [pos(6, 5)], Plateau),
    coups_legaux(Plateau, noir, [Coup]),
    Coup == coup(pos(6, 5), [pos(4, 3)], [pos(5, 4)]).

test(une_dame_peut_prendre_a_distance) :-
    plateau_de_test([], [pos(6, 5)], PlateauVide),
    remplacer_case(PlateauVide, pos(4, 3), dame_blanche, Plateau),
    coups_legaux(Plateau, blanc, Coups),
    memberchk(coup(pos(4, 3), [pos(7, 6)], [pos(6, 5)]), Coups).

test(un_pion_promu_termine_sa_rafle) :-
    plateau_de_test([pos(8, 3)], [pos(9, 4), pos(9, 6)], Plateau),
    coups_legaux(Plateau, blanc, [Coup]),
    Coup == coup(pos(8, 3), [pos(10, 5)], [pos(9, 4)]).

test(appliquer_coup_promeut_le_pion) :-
    plateau_de_test([pos(8, 3)], [pos(9, 4), pos(9, 6)], Plateau),
    coups_legaux(Plateau, blanc, [Coup]),
    appliquer_coup(Plateau, Coup, NouveauPlateau, blanc),
    case_a(NouveauPlateau, pos(10, 5), dame_blanche).

test(choisit_uniquement_une_prise_maximale) :-
    plateau_de_test([pos(4, 3), pos(4, 7)],
                    [pos(5, 4), pos(7, 6), pos(5, 8)],
                    Plateau),
    coups_legaux(Plateau, blanc, [Coup]),
    Coup == coup(pos(4, 3), [pos(6, 5), pos(8, 7)],
                 [pos(5, 4), pos(7, 6)]).

test(echoue_quand_aucun_coup_n_est_possible) :-
    plateau_de_test([], [], Plateau),
    \+ ia_aleatoire(Plateau, _, blanc).

test(un_pion_ne_peut_pas_sortir_du_plateau) :-
    plateau_de_test([pos(9, 2)], [], Plateau),
    coups_legaux(Plateau, blanc, Coups),
    Coups == [coup(pos(9, 2), [pos(10, 1)], []),
              coup(pos(9, 2), [pos(10, 3)], [])].

plateau_de_test(Blancs, Noirs, Plateau) :-
    findall(Rangee,
            ( between(1, 10, Ligne),
              findall(Case,
                      ( between(1, 10, Colonne),
                        case_initiale(Ligne, Colonne, Case)
                      ),
                      Rangee)
            ),
            PlateauVide),
    placer_pions(Blancs, pion_blanc, PlateauVide, PlateauAvecBlancs),
    placer_pions(Noirs, pion_noir, PlateauAvecBlancs, Plateau).

case_initiale(Ligne, Colonne, case_claire) :-
    0 is (Ligne + Colonne) mod 2.
case_initiale(Ligne, Colonne, case_vide) :-
    1 is (Ligne + Colonne) mod 2.

placer_pions([], _, Plateau, Plateau).
placer_pions([Position|Positions], Piece, Plateau, PlateauFinal) :-
    remplacer_case(Plateau, Position, Piece, PlateauSuivant),
    placer_pions(Positions, Piece, PlateauSuivant, PlateauFinal).

:- end_tests(tests_ia_aleatoire).
