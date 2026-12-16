% Jeu de morpion utilisé avec l'IA.
% Source d'inspiration : Robert Pinchbeck, CST 381 Final Project (2006).
% http://www.robertpinchbeck.com/college/work/prolog/
% Les cases sont numérotées de 1 à 9, de gauche à droite et de haut en bas.

adversaire(x, o).
adversaire(o, x).

% Les lignes, colonnes et diagonales gagnantes.
ligne(1, 2, 3).
ligne(4, 5, 6).
ligne(7, 8, 9).
ligne(1, 4, 7).
ligne(2, 5, 8).
ligne(3, 6, 9).
ligne(1, 5, 9).
ligne(3, 5, 7).


% Lit le contenu de la case numéro N.
case(Plateau, N, Valeur) :-
    nth1(N, Plateau, Valeur).

% Remplace le contenu de la case numéro N.
modifier_case([_|T], 1, V, [V|T]) :- !.
modifier_case([H|T], N, V, [H|T2]) :-
    N > 1,
    N1 is N - 1,
    modifier_case(T, N1, V, T2).

% Réussit si le joueur a aligné trois symboles.
gagnant(Plateau, J) :-
    ligne(A, B, C),
    case(Plateau, A, J),
    J \== v,
    case(Plateau, B, J),
    case(Plateau, C, J).


% Crée le plateau initial.
etat_initial(etat([v,v,v, v,v,v, v,v,v], x)).

% Donne les cases libres, sauf si un joueur a déjà gagné.
coups(etat(Plateau, _), []) :-
    gagnant(Plateau, _), !.
coups(etat(Plateau, _), Coups) :-
    findall(N, case(Plateau, N, v), Coups).

% Joue un coup et passe la main à l'autre joueur.
jouer(etat(Plateau, J), N, etat(Plateau2, J2)) :-
    case(Plateau, N, v),
    modifier_case(Plateau, N, J, Plateau2),
    adversaire(J, J2).

% Indique si la partie se termine par une victoire ou une égalité.
fin_partie(etat(Plateau, _), gagne(J)) :-
    gagnant(Plateau, J), !.
fin_partie(etat(Plateau, _), nulle) :-
    \+ memberchk(v, Plateau).

% Évalue le plateau du point de vue du joueur qui doit jouer.
evaluer(etat(Plateau, J), 100) :-
    gagnant(Plateau, J), !.
evaluer(etat(Plateau, J), -100) :-
    adversaire(J, Adv),
    gagnant(Plateau, Adv), !.
evaluer(etat(Plateau, J), Score) :-
    adversaire(J, Adv),
    lignes_ouvertes(Plateau, J, NJ),
    lignes_ouvertes(Plateau, Adv, NAdv),
    Score is NJ - NAdv.

% Compte les lignes qui ne contiennent aucun symbole adverse.
lignes_ouvertes(Plateau, J, N) :-
    adversaire(J, Adv),
    findall(l,
            ( ligne(A, B, C),
              \+ ( member(K, [A, B, C]), case(Plateau, K, Adv) ) ),
            L),
    length(L, N).

% Affiche le plateau et le joueur qui doit jouer.
afficher(etat(Plateau, J)) :-
    nl,
    afficher_ligne(Plateau, 1),
    write('---+---+---'), nl,
    afficher_ligne(Plateau, 4),
    write('---+---+---'), nl,
    afficher_ligne(Plateau, 7),
    write('Au tour de : '), write(J), nl.

afficher_ligne(Plateau, N) :-
    N2 is N + 1,
    N3 is N + 2,
    afficher_case(Plateau, N),  write('|'),
    afficher_case(Plateau, N2), write('|'),
    afficher_case(Plateau, N3), nl.

afficher_case(Plateau, N) :-
    case(Plateau, N, V),
    write(' '),
    (   V == v -> write(N) ; write(V) ),
    write(' ').