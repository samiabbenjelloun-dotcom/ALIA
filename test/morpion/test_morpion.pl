% Lancer avec : swipl -q -s test/morpion/test_morpion.pl -g run_tests -t halt
:- use_module(library(plunit)).
:- ensure_loaded('../../morpion.pl').
:- ensure_loaded('../../ia/morpion.pl').

% Affiche le nom et le resultat de chaque test au lieu d'un simple point.
:- multifile user:message_hook/3.

user:message_hook(plunit(progress(_, Nom, Resultat)), _, _) :-
    !,
    (   memberchk(Resultat, [passed, nondet])
    ->  format('OK - ~w~n', [Nom])
    ;   format('ECHEC - ~w (~w)~n', [Nom, Resultat])
    ).

:- begin_tests(ia_morpion).

% meilleur_coup/4 doit toujours proposer un coup de la liste des coups legaux.
test(meilleur_coup_est_legal) :-
    etat_initial(Etat),
    coups(Etat, CoupsLegaux),
    meilleur_coup(Etat, 3, Coup, _),
    assertion(memberchk(Coup, CoupsLegaux)).

% meilleur_coup/4 doit choisir la case 3 pour completer la ligne et gagner.
test(meilleur_coup_gagne_immediatement) :-
    Etat = etat([x,x,v, o,o,v, v,v,v], x),
    meilleur_coup(Etat, 1, Coup, Valeur),
    assertion(Coup =:= 3),
    assertion(Valeur =:= 100).

% L'IA doit bloquer en case 3 la ligne gagnante immediate des o.
test(meilleur_coup_bloque_une_victoire_adverse) :-
    Etat = etat([o,o,v, x,v,v, v,x,v], x),
    meilleur_coup(Etat, 2, Coup, _),
    assertion(Coup =:= 3).

% negamax/3 doit evaluer a -100 une position deja gagnee par l'adversaire.
test(negamax_evalue_une_victoire_du_joueur_adverse) :-
    Etat = etat([x,x,x, o,o,v, v,v,v], o),
    negamax(Etat, 4, Valeur),
    assertion(Valeur =:= -100).

% negamax/3 doit evaluer a 0 une partie terminee sans gagnant.
test(negamax_evalue_un_match_nul) :-
    Etat = etat([x,o,x, x,o,o, o,x,x], x),
    negamax(Etat, 4, Valeur),
    assertion(Valeur =:= 0).

:- end_tests(ia_morpion).