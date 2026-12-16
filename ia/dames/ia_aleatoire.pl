:- use_module(library(random)).
:- ensure_loaded('../../prolog/dames/regles.pl').

% Choisit au hasard un coup légal.
ia_aleatoire(Plateau, Coup, Joueur) :-
    coups_legaux(Plateau, Joueur, Coups),
    ia_aleatoire(Coups, Coup).

% Choisit au hasard dans une liste de coups déjà calculée.
ia_aleatoire(Coups, Coup) :-
    random_member(Coup, Coups),
    !.
