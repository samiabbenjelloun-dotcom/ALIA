:- use_module(library(readutil)).
:- ensure_loaded(morpion).
:- ensure_loaded('ia/morpion.pl').

:- initialization(main, main).

main :-
    nl,
    writeln('=== Morpion ==='),
    writeln('1. Humain contre IA'),
    writeln('2. IA contre IA'),
    lire_entier('Choisissez un mode (1 ou 2) : ', 1, 2, Mode),
    lire_entier('Profondeur de recherche (1 a 5) : ', 1, 5, Profondeur),
    etat_initial(Etat),
    (   Mode =:= 1
    ->  choisir_joueur_humain(Humain),
        jouer_partie(Etat, Humain, Profondeur)
    ;   jouer_partie(Etat, aucun, Profondeur)
    ).

choisir_joueur_humain(Humain) :-
    nl,
    writeln('1. Jouer avec x (commence)'),
    writeln('2. Jouer avec o'),
    lire_entier('Votre choix (1 ou 2) : ', 1, 2, Choix),
    ( Choix =:= 1 -> Humain = x ; Humain = o ).

lire_entier(Invite, Min, Max, Valeur) :-
    format('~w', [Invite]),
    flush_output,
    read_line_to_string(user_input, Ligne),
    (   Ligne == end_of_file
    ->  halt(0)
    ;   normalize_space(string(Texte), Ligne),
        (   number_string(Nombre, Texte),
            integer(Nombre),
            between(Min, Max, Nombre)
        ->  Valeur = Nombre
        ;   format('Entrez un entier entre ~d et ~d.~n', [Min, Max]),
            lire_entier(Invite, Min, Max, Valeur)
        )
    ).

jouer_partie(Etat, _, _) :-
    fin_partie(Etat, Resultat),
    !,
    afficher(Etat),
    afficher_resultat(Resultat).
jouer_partie(Etat, Humain, Profondeur) :-
    afficher(Etat),
    jouer_tour(Etat, Humain, Profondeur, EtatSuivant),
    jouer_partie(EtatSuivant, Humain, Profondeur).

jouer_tour(Etat, Humain, Profondeur, EtatSuivant) :-
    Etat = etat(_, Joueur),
    (   Joueur == Humain
    ->  choisir_coup_humain(Etat, Coup)
    ;   meilleur_coup(Etat, Profondeur, Coup, Valeur),
        format('L''IA (~w) joue en case ~d (score : ~w).~n', [Joueur, Coup, Valeur])
    ),
    jouer(Etat, Coup, EtatSuivant).

choisir_coup_humain(Etat, Coup) :-
    coups(Etat, CoupsLegaux),
    lire_entier('Votre coup (case 1 a 9) : ', 1, 9, Proposition),
    (   memberchk(Proposition, CoupsLegaux)
    ->  Coup = Proposition
    ;   writeln('Cette case est deja occupee. Choisissez une case libre.'),
        choisir_coup_humain(Etat, Coup)
    ).

afficher_resultat(gagne(Joueur)) :-
    format('Partie terminee : ~w gagne !~n', [Joueur]).
afficher_resultat(nulle) :-
    writeln('Partie terminee : match nul.').
