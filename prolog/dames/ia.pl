%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% ia.pl -- Moteur IA générique : NegaMax (sans élagage pour l'instant)
%%%
%%% Utilise uniquement l'interface du jeu chargé :
%%%   coups_legaux/3, appliquer_coup/3, couleur_adverse/2, evaluer/3
%%% evaluer/3 doit donner le score du point de vue du joueur QUI DOIT JOUER.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%







% --------------------------------- util -----------------------------------------




% ---------------------------------------------------------------------------------




% infini(-Valeur)
% Borne utilisée à la place de l'infini : plus grande que tout score possible
% (les victoires valent 100 au morpion).
infini(1000).


% meilleur_coup(+Plateau, +Couleur, +Prof, -Coup, -Valeur)
% Point d'entrée de l'IA (appelé par la boucle de jeu).
% Renvoie le meilleur coup pour le joueur Couleur dans Plateau,
% en cherchant jusqu'à la profondeur Prof, ainsi que sa valeur.
%
% Pseudo-code :
%   Coups <- liste des coups légaux de Couleur dans Plateau
%   pour chaque Coup de Coups :
%       Fils   <- Plateau après avoir joué Coup
%       Valeur <- -negamax(Fils, Adverse, Prof - 1)
%   renvoyer le Coup qui a la plus grande Valeur


meilleur_coup(Plateau, Couleur, Prof, Coup, Valeur) :-
    coups_legaux(Plateau, Couleur, L),    % tous les coups possibles
    couleur_adverse(Couleur, Adverse),    % changement de joueur : après le coup, c'est à l'adversaire
    Prof1 is Prof - 1,
    findall(-(V,X),                          % on garde des paires Valeur-Coup
            ( member(X, L),
              appliquer_coup(Plateau, X, Fils),   % plateau après le coup X
              negamax(Fils, Adverse, Prof1, VFils),
              V is -VFils ),              % on inverse : point de vue du joueur courant
            Paires),
    max_member(Valeur-Coup, Paires).      % la paire avec la plus grande valeur




% negamax(+Plateau, +Couleur, +Prof, -Valeur)
% Valeur de la position Plateau, du point de vue du joueur Couleur (qui doit jouer),
% en cherchant jusqu'à la profondeur Prof.
%
% Pseudo-code :
%   si Prof = 0 ou Plateau est terminal :
%       Valeur <- evaluer(Plateau, Couleur)
%   sinon :
%       Coups  <- liste des coups légaux de Couleur dans Plateau
%       Valeur <- valeur_max(Coups, Plateau, Couleur, Prof - 1)

negamax(Plateau, Couleur, Prof, Valeur) :-
    (   ( Prof = 0 ; terminal(Plateau, Couleur) )
    ->  evaluer(Plateau, Couleur, Valeur)
    ;   Prof1 is Prof - 1,
        coups_legaux(Plateau, Couleur, Coups),
        valeur_max(Coups, Plateau, Couleur, Prof1, Valeur)
    ).



% valeur_max(+Coups, +Plateau, +Couleur, +Prof, -Valeur)
% Parcourt la liste Coups et renvoie le maximum de -negamax(Fils, Adverse, Prof)
% pour tous les fils de Plateau.
%
% Pseudo-code :
%   Meilleur <- -infini
%   pour chaque Coup de Coups :
%       Fils     <- Plateau après avoir joué Coup
%       V        <- -negamax(Fils, Adverse, Prof)
%       Meilleur <- max(Meilleur, V)
%   Valeur <- Meilleur
%
% En Prolog, par récursion sur la liste :
%   liste vide       -> Valeur = -infini
%   liste [C | Reste] -> V1 = -negamax(fils de C), V2 = valeur_max(Reste),
%                        Valeur = max(V1, V2)



%Cas de base
valeur_max([], _, _, _, Valeur) :-
    infini(I),                    % initialiser I = 1000.#
    Valeur is -I.

%Cas recursive
valeur_max( [C|Reste], Plateau, Couleur, Prof, Valeur ) :-
    appliquer_coup(Plateau, C, Fils),
    couleur_adverse(Couleur, Adverse),    % changement de joueur : le fils est évalué pour l'adversaire
    negamax(Fils, Adverse, Prof, V0),
    V1 is -V0,
    valeur_max(Reste, Plateau, Couleur, Prof, V2),
    Valeur is max(V1,V2).



% terminal(+Plateau, +Couleur)
% Vrai si la partie est finie dans Plateau :
% le joueur Couleur n'a plus aucun coup légal (défaite aux dames).
%
% Pseudo-code :
%   si coups_legaux(Plateau, Couleur, []) : vrai
%   sinon : faux
terminal(Plateau, Couleur) :- coups_legaux(Plateau, Couleur, []).



% compter(+Cases, +Couleur, -N)
% N est le nombre de pièces (pions et dames) de Couleur dans la liste Cases.

% Cas de base
compter([], _, 0).

% La case contient une pièce de Couleur : on compte 1
compter([H|T], Couleur, N) :-
    couleur_piece(H, Couleur),
    compter(T, Couleur, N0),
    N is N0 + 1.

% La case ne contient pas de pièce de Couleur (adverse, vide ou claire) : on ne compte pas
compter([H|T], Couleur, N) :-
    \+ couleur_piece(H, Couleur),
    compter(T, Couleur, N).


% evaluer(+Plateau, +Couleur, -Score)
% Heuristique simple : (mes pièces) - (pièces adverses),
% du point de vue de Couleur, le joueur qui doit jouer.
evaluer(Plateau, Couleur, Score) :-
    flatten(Plateau, Cases),              % liste de listes -> liste simple (sans effet si déjà plate)
    couleur_adverse(Couleur, Adverse),
    compter(Cases, Couleur, NMoi),
    compter(Cases, Adverse, NAdv),
    Score is NMoi - NAdv.