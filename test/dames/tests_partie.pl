:- begin_tests(tests_partie).

:- consult('../../prolog/dames/partie.pl').

test(cinquante_demi_coups_font_un_nul_dans_la_boucle) :-
    plateau_initial(Plateau),
    historique_de_dames_sans_prise(Historique),
    with_output_to(string(Sortie),
                   once(tour_partie(Plateau, blanc, inutilise, inutilise,
                                    Historique, afficher, Resultat))),
    Resultat == match_nul(sans_progression),
    once(sub_string(Sortie, _, _, _, "Match nul : 25 tours")).

test(quarante_neuf_demi_coups_ne_suffisent_pas) :-
    historique_de_dames_sans_prise(Historique50),
    Historique50 = [_|Historique49],
    resultat_fin_partie(blanc, [coup_legal], Historique49, continuer).

test(un_mouvement_de_pion_interrompt_la_serie) :-
    historique_de_dames_sans_prise(Historique50),
    Historique50 = [_|Historique49],
    Coup = coup(position(7, 3), [position(6, 2)]),
    Historique = [coup_joue(blanc, Coup, pion_bouge)|Historique49],
    \+ vingt_cinq_tours_sans_progression(Historique).

test(une_prise_interrompt_la_serie) :-
    historique_de_dames_sans_prise(Historique50),
    Historique50 = [_|Historique49],
    Coup = coup(position(4, 4), [position(7, 7)]),
    Historique = [coup_joue(blanc, Coup, prise)|Historique49],
    \+ vingt_cinq_tours_sans_progression(Historique).

test(historique_reconnait_un_deplacement_de_dame_sans_prise) :-
    once((
        plateau_de_test([piece(dame_blanche, 4, 4)], Plateau),
        Coup = coup(position(4, 4), [position(3, 3)]),
        appliquer_coup(Plateau, Coup, NouveauPlateau),
        enregistrer_coup(Plateau, Coup, NouveauPlateau, blanc, [],
                         [coup_joue(blanc, Coup, dame_sans_prise)])
    )).

test(historique_reconnait_le_deplacement_d_un_pion) :-
    once((
        plateau_de_test([piece(pion_blanc, 7, 3)], Plateau),
        Coup = coup(position(7, 3), [position(6, 2)]),
        appliquer_coup(Plateau, Coup, NouveauPlateau),
        enregistrer_coup(Plateau, Coup, NouveauPlateau, blanc, [],
                         [coup_joue(blanc, Coup, pion_bouge)])
    )).

test(historique_reconnait_une_prise_de_dame) :-
    once((
        plateau_de_test([
            piece(dame_blanche, 4, 4),
            piece(pion_noir, 6, 6)
        ], Plateau),
        Coup = coup(position(4, 4), [position(7, 7)]),
        appliquer_coup(Plateau, Coup, NouveauPlateau),
        enregistrer_coup(Plateau, Coup, NouveauPlateau, blanc, [],
                         [coup_joue(blanc, Coup, prise)])
    )).

test(un_joueur_sans_coup_est_declare_perdant) :-
    once((
        plateau_de_test([
            piece(pion_blanc, 1, 1),
            piece(pion_noir, 5, 5)
        ], Plateau),
        coups_legaux(Plateau, blanc, []),
        with_output_to(string(Sortie),
                       tour_partie(Plateau, blanc, inutilise, inutilise,
                                   [], afficher, Resultat)),
        Resultat == victoire(noir),
        sub_string(Sortie, _, _, _, "Le joueur blanc n'a plus de coup legal")
    )).

test(l_affichage_du_nul_ne_designe_pas_de_gagnant) :-
    with_output_to(string(Sortie),
                   afficher_resultat(match_nul(sans_progression), _, _)),
    once(sub_string(Sortie, _, _, _, "match nul")),
    \+ once(sub_string(Sortie, _, _, _, "Vainqueur")).

test(l_affichage_de_la_victoire_identifie_le_gagnant) :-
    with_output_to(string(Sortie),
                   afficher_resultat(victoire(noir), joueur, ia(random, ia))),
    once(sub_string(Sortie, _, _, _, "Vainqueur : ia")).

test(ia_utilise_le_score_heuristique) :-
    plateau_de_test([
        piece(pion_blanc, 7, 3),
        piece(pion_noir, 1, 1)
    ], Plateau),
    evaluer(Plateau, blanc, Score),
    assertion(Score =:= 5).

test(ia_choisit_un_coup_legal) :-
    plateau_initial(Plateau),
    coups_legaux(Plateau, blanc, CoupsLegaux),
    meilleur_coup(Plateau, blanc, 1, Coup, _),
    assertion(memberchk(Coup, CoupsLegaux)).

historique_de_dames_sans_prise(Historique) :-
    findall(coup_joue(Joueur, coup(position(4, 4), [position(3, 3)]),
                      dame_sans_prise),
            ( between(1, 25, _),
              member(Joueur, [blanc, noir])
            ),
            HistoriqueChronologique),
    reverse(HistoriqueChronologique, Historique).

plateau_de_test(Pieces, Plateau) :-
    plateau_initial(PlateauInitial),
    vider_plateau(PlateauInitial, PlateauVide),
    placer_pieces(Pieces, PlateauVide, Plateau).

vider_plateau([], []).
vider_plateau([case_claire|Cases], [case_claire|CasesVides]) :-
    !,
    vider_plateau(Cases, CasesVides).
vider_plateau([_|Cases], [case_vide|CasesVides]) :-
    vider_plateau(Cases, CasesVides).

placer_pieces([], Plateau, Plateau).
placer_pieces([piece(Piece, Ligne, Colonne)|Pieces], Plateau, NouveauPlateau) :-
    modifier_case(Plateau, position(Ligne, Colonne), Piece, PlateauSuivant),
    placer_pieces(Pieces, PlateauSuivant, NouveauPlateau).

:- end_tests(tests_partie).
