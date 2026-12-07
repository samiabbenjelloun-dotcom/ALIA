%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% ia_morpion.pl -- Moteur IA générique : NegaMax (sans élagage pour l'instant)
%%%
%%% Utilise uniquement l'interface du jeu chargé :
%%%   coups/2, jouer/3, fin_partie/2, evaluer/2
%%% evaluer/2 doit donner le score du point de vue du joueur QUI DOIT JOUER.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%







% --------------------------------- util -----------------------------------------




% ---------------------------------------------------------------------------------




% infini(-Valeur)
% Borne utilisée à la place de l'infini : plus grande que tout score possible
% (les victoires valent 100 au morpion).
infini(1000).


% meilleur_coup(+Etat, +Prof, -Coup, -Valeur)
% Point d'entrée de l'IA (appelé par la boucle de jeu).
% Renvoie le meilleur coup pour le joueur qui doit jouer dans Etat,
% en cherchant jusqu'à la profondeur Prof, ainsi que sa valeur.
%
% Pseudo-code :
%   Coups <- liste des coups légaux de Etat
%   pour chaque Coup de Coups :
%       Fils   <- Etat après avoir joué Coup
%       Valeur <- -negamax(Fils, Prof - 1)
%   renvoyer le Coup qui a la plus grande Valeur


meilleur_coup(Etat, Prof, Coup, Valeur) :-
    coups(Etat, L),                       % tous les coups possibles
    Prof1 is Prof - 1,
    findall(-(V,X),                          % on garde des paires Valeur-Coup
            ( member(X, L),
              jouer(Etat, X, Fils),       % état après le coup X
              negamax(Fils, Prof1, VFils),
              V is -VFils ),              % on inverse : point de vue du joueur courant
            Paires),
    max_member(Valeur-Coup, Paires).      % la paire avec la plus grande valeur




% negamax(+Etat, +Prof, -Valeur)
% Valeur de la position Etat, du point de vue du joueur qui doit jouer,
% en cherchant jusqu'à la profondeur Prof.
%
% Pseudo-code :
%   si Prof = 0 ou Etat est terminal :
%       Valeur <- evaluer(Etat)
%   sinon :
%       Coups  <- liste des coups légaux de Etat
%       Valeur <- valeur_max(Coups, Etat, Prof - 1)

negamax(Etat, Prof, Valeur) :-
    (   ( Prof = 0 ; terminal(Etat) )
    ->  evaluer(Etat, Valeur)
    ;   Prof1 is Prof - 1,
        coups(Etat, Coups),
        valeur_max(Coups, Etat, Prof1, Valeur)
    ).



% valeur_max(+Coups, +Etat, +Prof, -Valeur)
% Parcourt la liste Coups et renvoie le maximum de -negamax(Fils, Prof)
% pour tous les fils de Etat.
%
% Pseudo-code :
%   Meilleur <- -infini
%   pour chaque Coup de Coups :
%       Fils     <- Etat après avoir joué Coup
%       V        <- -negamax(Fils, Prof)
%       Meilleur <- max(Meilleur, V)
%   Valeur <- Meilleur
%
% En Prolog, par récursion sur la liste :
%   liste vide       -> Valeur = -infini
%   liste [C | Reste] -> V1 = -negamax(fils de C), V2 = valeur_max(Reste),
%                        Valeur = max(V1, V2)



%Cas de base
valeur_max([], _, _, Valeur) :-
    infini(I),                    % initialiser I = 1000.#
    Valeur is -I.

%Cas recursive
valeur_max( [C|Reste], Etat, Prof, Valeur ) :- 
    jouer(Etat, C, Fils),
    negamax(Fils, Prof, V0),
    V1 is -V0,
    valeur_max(Reste, Etat, Prof, V2),
    Valeur is max(V1,V2).
    


% terminal(+Etat)
% Vrai si la partie est finie dans Etat :
% soit fin_partie/2 réussit (victoire ou nulle),
% soit le joueur n'a plus aucun coup légal (défaite aux dames).
%
% Pseudo-code :
%   si fin_partie(Etat, _) réussit : vrai
%   sinon si coups(Etat, []) : vrai
%   sinon : faux
terminal(Etat) :-
    fin_partie(Etat, _) ; coups(Etat, []).