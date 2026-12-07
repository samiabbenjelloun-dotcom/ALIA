:- begin_tests(tests_ia_aleatoire).

:- consult('../../ia/dames/ia_aleatoire.pl').

test(choisit_un_coup_legal_au_format_des_regles) :-
    plateau_initial(Plateau),
    coups_legaux(Plateau, blanc, CoupsLegaux),
    ia_aleatoire(Plateau, Coup, blanc),
    memberchk(Coup, CoupsLegaux).

test(choisit_dans_la_liste_legale_deja_calculee) :-
    plateau_initial(Plateau),
    coups_legaux(Plateau, blanc, CoupsLegaux),
    ia_aleatoire(CoupsLegaux, Coup),
    memberchk(Coup, CoupsLegaux).

test(echoue_quand_aucun_coup_n_est_possible) :-
    plateau_sans_pieces(Plateau),
    \+ ia_aleatoire(Plateau, _, blanc).

test(echoue_avec_une_liste_de_coups_vide) :-
    \+ ia_aleatoire([], _).

plateau_sans_pieces(Plateau) :-
    plateau_initial(PlateauInitial),
    vider_plateau(PlateauInitial, Plateau).

vider_plateau([], []).
vider_plateau([Rangee|Rangees], [RangeeVide|RangeesVides]) :-
    vider_cases(Rangee, RangeeVide),
    vider_plateau(Rangees, RangeesVides).

vider_cases([], []).
vider_cases([case_claire|Cases], [case_claire|CasesVides]) :-
    !,
    vider_cases(Cases, CasesVides).
vider_cases([_|Cases], [case_vide|CasesVides]) :-
    vider_cases(Cases, CasesVides).

:- end_tests(tests_ia_aleatoire).
