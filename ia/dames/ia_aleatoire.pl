:- use_module(library(random)).
:- ensure_loaded('../../prolog/dames/regles.pl').

% Choisit aleatoirement un coup parmi ceux fournis par regles.pl.
ia_aleatoire(Plateau, Coup, Joueur) :-
    coups_legaux(Plateau, Joueur, Coups),
    ia_aleatoire(Coups, Coup).

% Variante qui reutilise une liste de coups legaux deja calculee.
ia_aleatoire(Coups, Coup) :-
    random_member(Coup, Coups),
    !.
