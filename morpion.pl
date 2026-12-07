%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% morpion.pl -- Morpion (tic-tac-toe) implementant l'interface commune
%%%
%%% Inspire de : Robert Pinchbeck, CST 381 Final Project (2006)
%%% http://www.robertpinchbeck.com/college/work/prolog/
%%%
%%% Etat   : etat(Plateau, Joueur)
%%%   Plateau : liste de 9 cases (v = vide, x, o), numerotees 1..9
%%%             1 | 2 | 3
%%%             4 | 5 | 6
%%%             7 | 8 | 9
%%%   Joueur  : x ou o (x commence)
%%% Coup   : numero de la case jouee (1..9)
%%%
%%% Interface commune (utilisee par ia.pl) :
%%%   etat_initial/1, coups/2, jouer/3, fin_partie/2, evaluer/2, afficher/1
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% FAITS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

adversaire(x, o).
adversaire(o, x).

% Les 8 alignements gagnants
ligne(1, 2, 3).
ligne(4, 5, 6).
ligne(7, 8, 9).
ligne(1, 4, 7).
ligne(2, 5, 8).
ligne(3, 6, 9).
ligne(1, 5, 9).
ligne(3, 5, 7).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% ACCES AU PLATEAU
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% case(+Plateau, ?N, ?Valeur) : Valeur est le contenu de la case N
case(Plateau, N, Valeur) :-
    nth1(N, Plateau, Valeur).

% modifier_case(+Plateau, +N, +Valeur, -NouveauPlateau)
modifier_case([_|T], 1, V, [V|T]) :- !.
modifier_case([H|T], N, V, [H|T2]) :-
    N > 1,
    N1 is N - 1,
    modifier_case(T, N1, V, T2).

% gagnant(+Plateau, ?Joueur) : Joueur a aligne trois symboles
gagnant(Plateau, J) :-
    ligne(A, B, C),
    case(Plateau, A, J),
    J \== v,
    case(Plateau, B, J),
    case(Plateau, C, J).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% INTERFACE COMMUNE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% etat_initial(-Etat)
etat_initial(etat([v,v,v, v,v,v, v,v,v], x)).

% coups(+Etat, -ListeCoups) : cases vides ; liste vide si la partie est finie
coups(etat(Plateau, _), []) :-
    gagnant(Plateau, _), !.
coups(etat(Plateau, _), Coups) :-
    findall(N, case(Plateau, N, v), Coups).

% jouer(+Etat, +Coup, -NouvelEtat)
jouer(etat(Plateau, J), N, etat(Plateau2, J2)) :-
    case(Plateau, N, v),
    modifier_case(Plateau, N, J, Plateau2),
    adversaire(J, J2).

% fin_partie(+Etat, -Resultat) : echoue si la partie continue

fin_partie(etat(Plateau, _), gagne(J)) :-
    gagnant(Plateau, J), !.
fin_partie(etat(Plateau, _), nulle) :-
    \+ memberchk(v, Plateau).

% evaluer(+Etat, -Score) : score du point de vue du joueur QUI DOIT JOUER
%   victoire : +100, defaite : -100
%   sinon : (lignes encore possibles pour moi) - (lignes possibles pour l'adversaire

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

% lignes_ouvertes(+Plateau, +J, -N) : nombre de lignes sans symbole adverse
lignes_ouvertes(Plateau, J, N) :-
    adversaire(J, Adv),
    findall(l,
            ( ligne(A, B, C),
              \+ ( member(K, [A, B, C]), case(Plateau, K, Adv) ) ),
            L),
    length(L, N).

% afficher(+Etat) : les cases vides affichent leur numero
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