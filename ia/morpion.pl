% IA de morpion avec recherche NegaMax.
% Une position gagnante vaut 100, donc cette borne est assez grande.
infini(1000).

% Choisit le meilleur coup jusqu'à la profondeur demandée.
meilleur_coup(Etat, Prof, Coup, Valeur) :-
    coups(Etat, L),
    Prof1 is Prof - 1,
    findall(-(V,X),
            ( member(X, L),
              jouer(Etat, X, Fils),
              negamax(Fils, Prof1, VFils),
              V is -VFils ),
            Paires),
    max_member(Valeur-Coup, Paires).

% Évalue la position ou cherche le meilleur score parmi les coups possibles.
negamax(Etat, Prof, Valeur) :-
    (   ( Prof = 0 ; terminal(Etat) )
    ->  evaluer(Etat, Valeur)
    ;   Prof1 is Prof - 1,
        coups(Etat, Coups),
        valeur_max(Coups, Etat, Prof1, Valeur)
    ).

% La liste vide donne le score minimal.
valeur_max([], _, _, Valeur) :-
    infini(I),
    Valeur is -I.

% Compare le score du coup courant aux suivants.
valeur_max( [C|Reste], Etat, Prof, Valeur ) :- 
    jouer(Etat, C, Fils),
    negamax(Fils, Prof, V0),
    V1 is -V0,
    valeur_max(Reste, Etat, Prof, V2),
    Valeur is max(V1,V2).

% Réussit si la partie est terminée ou si aucun coup n'est possible.
terminal(Etat) :-
    fin_partie(Etat, _) ; coups(Etat, []).