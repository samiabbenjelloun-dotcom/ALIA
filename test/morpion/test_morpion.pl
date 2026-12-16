% Pour lancer les tests : swipl -q -s test/morpion/test_morpion.pl -g run_tests -t halt
:- use_module(library(plunit)).
:- ensure_loaded('../../morpion.pl').
:- ensure_loaded('../../ia/morpion.pl').

% Affiche le résultat de chaque test.
:- multifile user:message_hook/3.

user:message_hook(plunit(progress(_, Nom, Resultat)), _, _) :-
    !,
    (   memberchk(Resultat, [passed, nondet])
    ->  format('OK - ~w~n', [Nom])
    ;   format('ECHEC - ~w (~w)~n', [Nom, Resultat])
    ).

:- begin_tests(ia_morpion).

% Le coup choisi doit être légal.
test(meilleur_coup_est_legal) :-
    etat_initial(Etat),
    coups(Etat, CoupsLegaux),
    meilleur_coup(Etat, 3, Coup, _),
    assertion(memberchk(Coup, CoupsLegaux)).

% L'IA doit choisir la case qui lui permet de gagner.
test(meilleur_coup_gagne_immediatement) :-
    Etat = etat([x,x,v, o,o,v, v,v,v], x),
    meilleur_coup(Etat, 1, Coup, Valeur),
    assertion(Coup =:= 3),
    assertion(Valeur =:= 100).

% L'IA doit empêcher l'adversaire de gagner au prochain tour.
test(meilleur_coup_bloque_une_victoire_adverse) :-
    Etat = etat([o,o,v, x,v,v, v,x,v], x),
    meilleur_coup(Etat, 2, Coup, _),
    assertion(Coup =:= 3).

% Une position gagnée par l'adversaire vaut -100.
test(negamax_evalue_une_victoire_du_joueur_adverse) :-
    Etat = etat([x,x,x, o,o,v, v,v,v], o),
    negamax(Etat, 4, Valeur),
    assertion(Valeur =:= -100).

% Une partie nulle vaut 0.
test(negamax_evalue_un_match_nul) :-
    Etat = etat([x,o,x, x,o,o, o,x,x], x),
    negamax(Etat, 4, Valeur),
    assertion(Valeur =:= 0).

:- end_tests(ia_morpion).