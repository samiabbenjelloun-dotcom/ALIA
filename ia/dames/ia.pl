% IA de dames avec recherche NegaMax et élagage Alpha-Beta.
% Les scores sont calculés du point de vue du joueur qui doit jouer.

% Borne supérieure des scores possibles.
infini(100000).

% Score d'une position où le joueur ne peut plus jouer.
perdu(-50000).

:- ensure_loaded('../../prolog/dames/regles.pl').
:- ensure_loaded(heuristique).



% Choisit le meilleur coup selon la profondeur demandée.
meilleur_coup(Plateau, Couleur, Prof, Coup, Valeur) :-
    coups_legaux(Plateau, Couleur, L),
    couleur_adverse(Couleur, Adverse),
    infini(I),
    Alpha is -I,
    Beta is I,
    Prof1 is Prof - 1,
    meilleur_coup_ab(L, Plateau, Adverse, Prof1,
                     Alpha, Beta, Coup, Valeur).


% Évalue les coups et conserve le meilleur.
meilleur_coup_ab([C|Reste], Plateau, Adverse, Prof,
                 Alpha, Beta, MeilleurCoup, MeilleureValeur) :-
    appliquer_coup(Plateau, C, Fils),
    NegBeta is -Beta,
    NegAlpha is -Alpha,
    negamax(Fils, Adverse, Prof, NegBeta, NegAlpha, V0),
    V is -V0,
    Alpha1 is max(Alpha, V),
    meilleur_coup_ab_suite(Reste, Plateau, Adverse, Prof,
                           Alpha1, Beta, C, V,
                           MeilleurCoup, MeilleureValeur).


% Arrête la recherche quand les autres coups ne peuvent plus changer le choix.
meilleur_coup_ab_suite(_, _, _, _, Alpha, Beta,
                       Coup, V, Coup, V) :-
    Alpha >= Beta, !.

% Tous les coups ont été examinés.
meilleur_coup_ab_suite([], _, _, _, _, _,
                       Coup, V, Coup, V) :- !.

% Évalue le coup suivant.
meilleur_coup_ab_suite([C|Reste], Plateau, Adverse, Prof,
                       Alpha, Beta, Coup0, V0,
                       MeilleurCoup, MeilleureValeur) :-
    appliquer_coup(Plateau, C, Fils),
    NegBeta is -Beta,
    NegAlpha is -Alpha,
    negamax(Fils, Adverse, Prof, NegBeta, NegAlpha, VFils),
    V is -VFils,
    (   V > V0
    ->  Coup1 = C,
        V1 = V
    ;   Coup1 = Coup0,
        V1 = V0
    ),
    Alpha1 is max(Alpha, V),
    meilleur_coup_ab_suite(Reste, Plateau, Adverse, Prof,
                           Alpha1, Beta, Coup1, V1,
                           MeilleurCoup, MeilleureValeur).


% Évalue la position ou cherche le meilleur coup jusqu'à la profondeur donnée.
negamax(Plateau, Couleur, Prof, Alpha, Beta, Valeur) :-
    (   Prof =< 0
    ->  evaluer(Plateau, Couleur, Valeur)
    ;   coups_legaux(Plateau, Couleur, Coups),
        (   Coups == []
        ->  perdu(Valeur)
        ;   Prof1 is Prof - 1,
            couleur_adverse(Couleur, Adverse),
            valeur_max_ab(Coups, Plateau, Adverse, Prof1,
                          Alpha, Beta, Valeur)
        )
    ).

% Cherche le meilleur score parmi les coups restants.
% Une liste vide correspond au score minimal.
valeur_max_ab([], _, _, _, _, _, Valeur) :-
    infini(I),
    Valeur is -I.

valeur_max_ab([C|Reste], Plateau, Adverse, Prof,
              Alpha, Beta, Valeur) :-
    appliquer_coup(Plateau, C, Fils),
    NegBeta is -Beta,
    NegAlpha is -Alpha,
    negamax(Fils, Adverse, Prof, NegBeta, NegAlpha, V0),
    V is -V0,
    Alpha1 is max(Alpha, V),
    (   Alpha1 >= Beta
    ->  Valeur = V
    ;   valeur_max_ab(Reste, Plateau, Adverse, Prof,
                      Alpha1, Beta, V2),
        Valeur is max(V, V2)
    ).
