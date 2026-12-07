%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% ia.pl -- Moteur IA générique : NegaMax avec élagage Alpha-Beta
%%%
%%% Utilise uniquement l'interface du jeu chargé (regles.pl) :
%%%   coups_legaux/3, appliquer_coup/3, couleur_adverse/2, couleur_piece/2
%%% Tous les scores sont donnés du point de vue du joueur QUI DOIT JOUER.
%%%
%%% Principe de l'élagage Alpha-Beta :
%%%   Alpha : meilleur score déjà garanti pour le joueur qui doit jouer
%%%   Beta  : score au-delà duquel l'adversaire évitera cette position
%%%   Dès que Alpha >= Beta, les coups restants ne peuvent plus changer
%%%   la décision : on arrête de les examiner (coupure).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


% --------------------------------- util -----------------------------------------

% infini(-Valeur)
% Borne utilisée à la place de l'infini : plus grande que tout score possible.
infini(1000).

% perdu(-Valeur)
% Score d'une position où le joueur qui doit jouer n'a plus aucun coup
% (défaite aux dames). Très négatif, mais strictement supérieur à -infini
% pour rester à l'intérieur de la fenêtre Alpha-Beta.
perdu(-900).

% ---------------------------------------------------------------------------------

:- ensure_loaded('../../prolog/dames/regles.pl').
:- ensure_loaded(heuristique).



% infini(-Valeur)
% Borne utilisée à la place de l'infini : plus grande que tout score possible
% (les victoires valent 100 au morpion).
infini(100000).


% meilleur_coup(+Plateau, +Couleur, +Prof, -Coup, -Valeur)
% Point d'entrée de l'IA (appelé par la boucle de jeu).
% Renvoie le meilleur coup pour Couleur dans Plateau, en cherchant
% jusqu'à la profondeur Prof, ainsi que sa valeur.
%
% Pseudo-code :
%   Alpha <- -infini, Beta <- +infini
%   Coups <- liste des coups légaux de Couleur
%   parcourir Coups avec meilleur_coup_ab (garde le coup de plus grande valeur)

meilleur_coup(Plateau, Couleur, Prof, Coup, Valeur) :-
    coups_legaux(Plateau, Couleur, L),        % tous les coups possibles
    couleur_adverse(Couleur, Adverse),        % changement de joueur : les fils sont à l'adversaire
    infini(I),
    Alpha is -I,                              % fenêtre initiale : ]-infini, +infini[
    Beta is I,
    Prof1 is Prof - 1,
    meilleur_coup_ab(L, Plateau, Adverse, Prof1,
                     Alpha, Beta, Coup, Valeur).


% meilleur_coup_ab(+Coups, +Plateau, +Adverse, +Prof,
%                  +Alpha, +Beta, -MeilleurCoup, -MeilleureValeur)
% Examine le premier coup : il devient le meilleur coup provisoire,
% puis meilleur_coup_ab_suite examine les coups restants.
% (Pas de clause pour la liste vide : sans coup légal, on échoue.)

meilleur_coup_ab([C|Reste], Plateau, Adverse, Prof,
                 Alpha, Beta, MeilleurCoup, MeilleureValeur) :-
    appliquer_coup(Plateau, C, Fils),         % plateau après le coup C
    NegBeta is -Beta,                         % bornes inversées ET échangées :
    NegAlpha is -Alpha,                       % le fils est vu par l'adversaire
    negamax(Fils, Adverse, Prof, NegBeta, NegAlpha, V0),
    V is -V0,                                 % on revient au point de vue du joueur courant
    Alpha1 is max(Alpha, V),
    meilleur_coup_ab_suite(Reste, Plateau, Adverse, Prof,
                           Alpha1, Beta, C, V,
                           MeilleurCoup, MeilleureValeur).


% meilleur_coup_ab_suite(+Coups, +Plateau, +Adverse, +Prof, +Alpha, +Beta,
%                        +CoupProvisoire, +ValeurProvisoire,
%                        -MeilleurCoup, -MeilleureValeur)
% Parcourt les coups restants en gardant le meilleur coup trouvé jusqu'ici.
%
% Pseudo-code :
%   si Alpha >= Beta : coupure, renvoyer le meilleur provisoire
%   si plus de coups  : renvoyer le meilleur provisoire
%   sinon :
%       V <- -negamax(Fils, Adverse, Prof, -Beta, -Alpha)
%       si V > ValeurProvisoire : le coup devient le meilleur provisoire
%       Alpha <- max(Alpha, V), continuer avec les coups restants

% Coupure Alpha-Beta : les coups restants sont inutiles
meilleur_coup_ab_suite(_, _, _, _, Alpha, Beta,
                       Coup, V, Coup, V) :-
    Alpha >= Beta, !.

% Tous les coups ont été examinés
meilleur_coup_ab_suite([], _, _, _, _, _,
                       Coup, V, Coup, V) :- !.

% Examiner le coup suivant
meilleur_coup_ab_suite([C|Reste], Plateau, Adverse, Prof,
                       Alpha, Beta, Coup0, V0,
                       MeilleurCoup, MeilleureValeur) :-
    appliquer_coup(Plateau, C, Fils),
    NegBeta is -Beta,
    NegAlpha is -Alpha,
    negamax(Fils, Adverse, Prof, NegBeta, NegAlpha, VFils),
    V is -VFils,
    (   V > V0                                % strictement meilleur : on garde le nouveau coup
    ->  Coup1 = C,                            % (en cas d'égalité, le premier coup est conservé)
        V1 = V
    ;   Coup1 = Coup0,
        V1 = V0
    ),
    Alpha1 is max(Alpha, V),
    meilleur_coup_ab_suite(Reste, Plateau, Adverse, Prof,
                           Alpha1, Beta, Coup1, V1,
                           MeilleurCoup, MeilleureValeur).


% negamax(+Plateau, +Couleur, +Prof, +Alpha, +Beta, -Valeur)
% Valeur de la position du point de vue de Couleur (le joueur qui doit jouer),
% en cherchant jusqu'à la profondeur Prof dans la fenêtre [Alpha, Beta].
%
% Pseudo-code :
%   si Prof <= 0 :
%       Valeur <- evaluer(Plateau, Couleur)
%   sinon :
%       Coups <- liste des coups légaux de Couleur
%       si Coups est vide : Valeur <- perdu (le joueur est bloqué)
%       sinon : Valeur <- valeur_max_ab(Coups, ...)
%
% La profondeur est testée AVANT de calculer les coups : aux feuilles
% (les positions les plus nombreuses), on évite un appel coûteux à coups_legaux.

negamax(Plateau, Couleur, Prof, Alpha, Beta, Valeur) :-
    (   Prof =< 0
    ->  evaluer(Plateau, Couleur, Valeur)
    ;   coups_legaux(Plateau, Couleur, Coups),    % calculés une seule fois par noeud
        (   Coups == []
        ->  perdu(Valeur)                         % plus aucun coup : défaite
        ;   Prof1 is Prof - 1,
            couleur_adverse(Couleur, Adverse),    % changement de joueur
            valeur_max_ab(Coups, Plateau, Adverse, Prof1,
                          Alpha, Beta, Valeur)
        )
    ).


% valeur_max_ab(+Coups, +Plateau, +Adverse, +Prof, +Alpha, +Beta, -Valeur)
% Maximum de -negamax(Fils, Adverse, Prof, -Beta, -Alpha) sur les coups,
% en s'arrêtant dès qu'une coupure Alpha-Beta est possible.
%
% Pseudo-code :
%   liste vide        -> Valeur = -infini
%   liste [C | Reste] -> V = -negamax(fils de C, -Beta, -Alpha)
%                        Alpha1 = max(Alpha, V)
%                        si Alpha1 >= Beta : coupure, Valeur = V
%                        sinon : Valeur = max(V, valeur_max_ab(Reste, Alpha1))

% Cas de base
valeur_max_ab([], _, _, _, _, _, Valeur) :-
    infini(I),
    Valeur is -I.

% Cas récursif
valeur_max_ab([C|Reste], Plateau, Adverse, Prof,
              Alpha, Beta, Valeur) :-
    appliquer_coup(Plateau, C, Fils),
    NegBeta is -Beta,
    NegAlpha is -Alpha,
    negamax(Fils, Adverse, Prof, NegBeta, NegAlpha, V0),
    V is -V0,
    Alpha1 is max(Alpha, V),
    (   Alpha1 >= Beta
    ->  Valeur = V                            % coupure : les coups restants sont ignorés
    ;   valeur_max_ab(Reste, Plateau, Adverse, Prof,
                      Alpha1, Beta, V2),
        Valeur is max(V, V2)
    ).


% ------------------------------ heuristique --------------------------------------

% compter(+Cases, +Couleur, -N)
% N est le nombre de pièces (pions et dames) de Couleur dans la liste Cases.

% Cas de base
compter([], _, 0).

% La case contient une pièce de Couleur : on compte 1
compter([H|T], Couleur, N) :-
    couleur_piece(H, Couleur),
    compter(T, Couleur, N0),
    N is N0 + 1.

% La case ne contient pas de pièce de Couleur (adverse, vide ou claire)
compter([H|T], Couleur, N) :-
    \+ couleur_piece(H, Couleur),
    compter(T, Couleur, N).


% evaluer(+Plateau, +Couleur, -Score)
% Heuristique matérielle simple : (mes pièces) - (pièces adverses),
% du point de vue de Couleur, le joueur qui doit jouer.
evaluer(Plateau, Couleur, Score) :-
    flatten(Plateau, Cases),                  % sans effet si le plateau est déjà plat
    couleur_adverse(Couleur, Adverse),
    compter(Cases, Couleur, NMoi),
    compter(Cases, Adverse, NAdv),
    Score is NMoi - NAdv.