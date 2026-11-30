:- use_module(library(lists)).
:- use_module(library(random)).

% ia_aleatoire(+Plateau, -Coup, +Joueur)
% Coup a la forme coup(pos(Ligne, Colonne), Parcours, Prises), avec des
% coordonnees a partir de 1. Parcours contient les arrivees successives;
% Prises contient les cases capturees dans le meme ordre.
ia_aleatoire(Plateau, Coup, Joueur) :-
    plateau_valide(Plateau),
    joueur_valide(Joueur),
    coups_legaux(Plateau, Joueur, Coups),
    random_member(Coup, Coups),
    !.

% jouer_aleatoire(+Plateau, +Joueur, -Coup, -NouveauPlateau)
% Choisit un coup aleatoire puis renvoie le plateau apres son application.
jouer_aleatoire(Plateau, Joueur, Coup, NouveauPlateau) :-
    ia_aleatoire(Plateau, Coup, Joueur),
    appliquer_coup(Plateau, Coup, NouveauPlateau, Joueur).

% appliquer_coup(+Plateau, +Coup, -NouveauPlateau, +Joueur)
% N'applique que les coups legaux du joueur indique.
appliquer_coup(Plateau, Coup, NouveauPlateau, Joueur) :-
    plateau_valide(Plateau),
    joueur_valide(Joueur),
    coups_legaux(Plateau, Joueur, Coups),
    memberchk(Coup, Coups),
    Coup = coup(Origine, Parcours, Prises),
    case_a(Plateau, Origine, Piece),
    appliquer_parcours(Plateau, Origine, Piece, Parcours, Prises, PlateauApresCoup),
    finaliser_plateau(PlateauApresCoup, Joueur, Piece, Parcours, NouveauPlateau).

appliquer_parcours(Plateau, Origine, Piece, [Destination], [], NouveauPlateau) :-
    remplacer_case(Plateau, Origine, case_vide, Plateau1),
    remplacer_case(Plateau1, Destination, Piece, NouveauPlateau).
appliquer_parcours(Plateau, Origine, Piece, Parcours, Prises, NouveauPlateau) :-
    Prises \= [],
    appliquer_rafle(Plateau, Origine, Piece, Parcours, Prises, NouveauPlateau).

appliquer_rafle(Plateau, _, _, [], [], Plateau).
appliquer_rafle(Plateau, Origine, Piece, [Destination|Parcours],
                [Prise|Prises], NouveauPlateau) :-
    remplacer_case(Plateau, Origine, case_vide, Plateau1),
    remplacer_case(Plateau1, Prise, case_vide, Plateau2),
    remplacer_case(Plateau2, Destination, Piece, Plateau3),
    appliquer_rafle(Plateau3, Destination, Piece, Parcours, Prises, NouveauPlateau).

finaliser_plateau(Plateau, Joueur, Piece, Parcours, NouveauPlateau) :-
    derniere_destination(Parcours, Destination),
    (   promotion(Piece, Joueur, Destination)
    ->  dame_joueur(Joueur, Dame),
        remplacer_case(Plateau, Destination, Dame, NouveauPlateau)
    ;   NouveauPlateau = Plateau
    ).

derniere_destination([Destination], Destination).
derniere_destination([_|Parcours], Destination) :-
    derniere_destination(Parcours, Destination).

% Renvoie uniquement les prises de longueur maximale lorsqu'une prise existe.
coups_legaux(Plateau, Joueur, Coups) :-
    findall(Coup, coup_de_prise(Plateau, Joueur, Coup), PrisesBrutes),
    sort(PrisesBrutes, Prises),
    (   Prises \= []
    ->  longueurs_prises(Prises, Longueurs),
        max_list(Longueurs, LongueurMax),
        include(prise_de_longueur(LongueurMax), Prises, Coups)
    ;   findall(Coup, coup_simple(Plateau, Joueur, Coup), SimplesBruts),
        sort(SimplesBruts, Coups)
    ).

%Le plateau doit être une liste de 10 éléments, puis on vérifie chaque ligne en commençant au numéro 1.
plateau_valide(Plateau) :-
    is_list(Plateau),
    length(Plateau, 10),
    verifier_lignes(Plateau, 1).

%Récursion sur les lignes : chacune doit être une liste de 10 cases, dont on vérifie le contenu. Le cas de base est la liste vide.
verifier_lignes([], _).
verifier_lignes([Ligne|Lignes], NumeroLigne) :-
    is_list(Ligne),
    length(Ligne, 10),
    verifier_cases(Ligne, NumeroLigne, 1),
    LigneSuivante is NumeroLigne + 1,
    verifier_lignes(Lignes, LigneSuivante).

%Même principe pour les colonnes, case par case.
verifier_cases([], _, _).
verifier_cases([Case|Cases], Ligne, Colonne) :-
    case_autorisee(Ligne, Colonne, Case),
    ColonneSuivante is Colonne + 1,
    verifier_cases(Cases, Ligne, ColonneSuivante).

%Si Ligne + Colonne est pair, la case est une case claire (non jouable) et ne peut contenir que case_claire.
%Si la somme est impaire, c'est une case sombre, qui peut contenir une case vide, un pion ou une dame de l'une ou l'autre couleur.
case_autorisee(Ligne, Colonne, case_claire) :-
    0 is (Ligne + Colonne) mod 2.
case_autorisee(Ligne, Colonne, Case) :-
    1 is (Ligne + Colonne) mod 2,
    memberchk(Case, [case_vide, pion_blanc, pion_noir, dame_blanche, dame_noire]).

%Seuls deux joueurs sont autorisés : blanc et noir.
joueur_valide(blanc).
joueur_valide(noir).

%On définit les relations entre les pièces et les joueurs, ainsi que les relations entre les pièces adverses.
piece_joueur(blanc, pion_blanc).
piece_joueur(blanc, dame_blanche).
piece_joueur(noir, pion_noir).
piece_joueur(noir, dame_noire).

piece_adverse(blanc, pion_noir).
piece_adverse(blanc, dame_noire).
piece_adverse(noir, pion_blanc).
piece_adverse(noir, dame_blanche).

%Énumère (par backtracking) toutes les cases du plateau et ne garde celles qui contiennent une pièce du joueur, en renvoyant sa position et son type.
position_joueur(Plateau, Joueur, pos(Ligne, Colonne), Piece) :-
    between(1, 10, Ligne),
    between(1, 10, Colonne),
    case_a(Plateau, pos(Ligne, Colonne), Piece),
    piece_joueur(Joueur, Piece).

%Lit le contenu d'une case : on prend la ligne n° Ligne, puis la colonne n° Colonne dans cette ligne.
case_a(Plateau, pos(Ligne, Colonne), Case) :-
    nth1(Ligne, Plateau, Rangee),
    nth1(Colonne, Rangee, Case).

%Pour chaque pièce du joueur, on tente de construire une séquence de prises. Les deux listes vides sont des accumulateurs (prises et parcours, à l'envers).
coup_de_prise(Plateau, Joueur, Coup) :-
    position_joueur(Plateau, Joueur, Origine, Piece),
    suite_de_prises(Plateau, Joueur, Origine, Piece, Origine,
                    [], [], Coup).

%Depuis la Position courante, on cherche toutes les étapes de capture possibles (case d'arrivée et pièce prise).
suite_de_prises(Plateau, Joueur, Origine, Piece, Position,
                PrisesInversees, ParcoursInverse, Coup) :-
    findall(etape(Destination, Prise),
            etape_de_prise(Plateau, Joueur, Position, Piece,
                           PrisesInversees, Destination, Prise),
            Etapes),
    (   Etapes = []
    ->  PrisesInversees \= [],
        finaliser_coup(Origine, ParcoursInverse, PrisesInversees, Coup)
        %S'il n'y a plus d'étape possible, la rafle est terminée. Elle est valide seulement si au moins une pièce a été prise (PrisesInversees \= []). On construit alors le coup final.
        %Sinon, on choisit une étape (le backtracking explorera toutes les possibilités) et on la joue sur une copie du plateau.
    ;   member(etape(Destination, Prise), Etapes),
        appliquer_prise(Plateau, Position, Destination, Prise, Piece, PlateauSuivant),
        (   promotion(Piece, Joueur, Destination)
        ->  finaliser_coup(Origine, [Destination|ParcoursInverse],
                           [Prise|PrisesInversees], Coup)
        ;   suite_de_prises(PlateauSuivant, Joueur, Origine, Piece, Destination,
                            [Prise|PrisesInversees],
                            [Destination|ParcoursInverse], Coup)
        )
    ).
%Remet les listes dans l'ordre chronologique et construit le terme coup(...)
finaliser_coup(Origine, ParcoursInverse, PrisesInversees,
               coup(Origine, Parcours, Prises)) :-
    reverse(ParcoursInverse, Parcours),
    reverse(PrisesInversees, Prises).

%Un pion peut capturer dans les 4 directions (avant et arrière), en sautant par-dessus une pièce adverse adjacente vers une case vide.
etape_de_prise(Plateau, Joueur, pos(Ligne, Colonne), Piece, Capturees,
               Destination, Prise) :-
    member(Piece, [pion_blanc, pion_noir]),
    diagonale(DL, DC),
    LignePrise is Ligne + DL,
    ColonnePrise is Colonne + DC,
    LigneArrivee is Ligne + 2 * DL,
    ColonneArrivee is Colonne + 2 * DC,
    dans_plateau(LigneArrivee, ColonneArrivee),
    Prise = pos(LignePrise, ColonnePrise),
    \+ memberchk(Prise, Capturees),                    % pas déjà prise
    case_a(Plateau, Prise, PiecePris),
    piece_adverse(Joueur, PiecePris),
    case_a(Plateau, pos(LigneArrivee, ColonneArrivee), case_vide),
    Destination = pos(LigneArrivee, ColonneArrivee).

etape_de_prise(Plateau, Joueur, Position, Piece, Capturees, Destination, Prise) :-
    dame_joueur(Joueur, Piece),
    diagonale(DL, DC),
    dame_cherche_prise(Plateau, Joueur, Position, DL, DC, Capturees,
                       Prise, ApresPrise),
    dame_cases_arrivee(Plateau, ApresPrise, DL, DC, Destination).

%On cherche la première pièce rencontrée dans la diagonale choisie. Si c'est une pièce adverse, on renvoie sa position et la case d'arrivée derrière elle.
dame_cherche_prise(Plateau, Joueur, pos(Ligne, Colonne), DL, DC, Capturees,
                   Prise, ApresPrise) :-
    LigneSuivante is Ligne + DL,
    ColonneSuivante is Colonne + DC,
    dans_plateau(LigneSuivante, ColonneSuivante),
    case_a(Plateau, pos(LigneSuivante, ColonneSuivante), Case),
    (   Case == case_vide
    ->  dame_cherche_prise(Plateau, Joueur, pos(LigneSuivante, ColonneSuivante),
                           DL, DC, Capturees, Prise, ApresPrise)
    ;   piece_adverse(Joueur, Case),
        Prise = pos(LigneSuivante, ColonneSuivante),
        \+ memberchk(Prise, Capturees),                % pièce déjà prise : bloque
        LigneApres is LigneSuivante + DL,
        ColonneApres is ColonneSuivante + DC,
        ApresPrise = pos(LigneApres, ColonneApres)
    ).

%On énumère les cases d'arrivée possibles derrière la pièce prise, tant qu'elles sont vides et dans le plateau.
dame_cases_arrivee(Plateau, pos(Ligne, Colonne), DL, DC, Destination) :-
    dans_plateau(Ligne, Colonne),
    case_a(Plateau, pos(Ligne, Colonne), case_vide),
    (   Destination = pos(Ligne, Colonne)
    ;   LigneSuivante is Ligne + DL,
        ColonneSuivante is Colonne + DC,
        dame_cases_arrivee(Plateau, pos(LigneSuivante, ColonneSuivante),
                           DL, DC, Destination)
    ).

%Applique une prise sur le plateau : on vide la case d'origine, la case de prise et on place la pièce à la destination.
appliquer_prise(Plateau, Origine, Destination, Prise, Piece, NouveauPlateau) :-
    remplacer_case(Plateau, Origine, case_vide, Plateau1),
    remplacer_case(Plateau1, Prise, case_vide, Plateau2),
    remplacer_case(Plateau2, Destination, Piece, NouveauPlateau).

%Remplace la case à la position donnée par la valeur donnée, en renvoyant un nouveau plateau.
remplacer_case(Plateau, pos(Ligne, Colonne), Valeur, NouveauPlateau) :-
    nth1(Ligne, Plateau, Rangee, AutresRangees),
    nth1(Colonne, Rangee, _, AutresCases),
    nth1(Colonne, NouvelleRangee, Valeur, AutresCases),
    nth1(Ligne, NouveauPlateau, NouvelleRangee, AutresRangees).

%Un pion blanc est promu en atteignant la ligne 10, un pion noir en atteignant la ligne 1.
promotion(pion_blanc, blanc, pos(10, _)).
promotion(pion_noir, noir, pos(1, _)).

%Une dame n'est jamais promue. Associe chaque joueur à sa dame correspondante.
dame_joueur(blanc, dame_blanche).
dame_joueur(noir, dame_noire).

%Pour chaque pièce du joueur, on énumère ses déplacements. Le coup a un seul point d'arrivée et aucune prise ([]).
coup_simple(Plateau, Joueur, coup(Origine, [Destination], [])) :-
    position_joueur(Plateau, Joueur, Origine, Piece),
    deplacement_simple(Plateau, Joueur, Origine, Piece, Destination).

%Un pion blanc avance d'une ligne vers le bas (+1), en diagonale gauche ou droite, vers une case vide.
deplacement_simple(Plateau, blanc, pos(Ligne, Colonne), pion_blanc,
                   pos(LigneArrivee, ColonneArrivee)) :-
    LigneArrivee is Ligne + 1,
    member(DC, [-1, 1]),
    ColonneArrivee is Colonne + DC,
    dans_plateau(LigneArrivee, ColonneArrivee),
    case_a(Plateau, pos(LigneArrivee, ColonneArrivee), case_vide).
deplacement_simple(Plateau, noir, pos(Ligne, Colonne), pion_noir,
                   pos(LigneArrivee, ColonneArrivee)) :-
    LigneArrivee is Ligne - 1,
    member(DC, [-1, 1]),
    ColonneArrivee is Colonne + DC,
    dans_plateau(LigneArrivee, ColonneArrivee),
    case_a(Plateau, pos(LigneArrivee, ColonneArrivee), case_vide).
%Une dame choisit une diagonale et peut aller sur n'importe quelle case vide de cette diagonale.
deplacement_simple(Plateau, _, pos(Ligne, Colonne), Piece, Destination) :-
    (Piece = dame_blanche ; Piece = dame_noire),
    diagonale(DL, DC),
    LigneSuivante is Ligne + DL,
    ColonneSuivante is Colonne + DC,
    dame_cases_deplacement(Plateau, LigneSuivante, ColonneSuivante,
                           DL, DC, Destination).
%Même logique que dame_cases_arrivee : chaque case vide rencontrée est une destination possible, et on s'arrête au premier obstacle ou au bord.
dame_cases_deplacement(Plateau, Ligne, Colonne, DL, DC, Destination) :-
    dans_plateau(Ligne, Colonne),
    case_a(Plateau, pos(Ligne, Colonne), case_vide),
    (   Destination = pos(Ligne, Colonne)
    ;   LigneSuivante is Ligne + DL,
        ColonneSuivante is Colonne + DC,
        dame_cases_deplacement(Plateau, LigneSuivante, ColonneSuivante,
                               DL, DC, Destination)
    ).

%Les 4 directions diagonales, sous forme de (delta ligne, delta colonne).
diagonale(-1, -1).
diagonale(-1, 1).
diagonale(1, -1).
diagonale(1, 1).

%Vérifie que les coordonnées sont entre 1 et 10.
dans_plateau(Ligne, Colonne) :-
    between(1, 10, Ligne),
    between(1, 10, Colonne).

%Transforme une liste de coups en liste d'entiers (le nombre de pièces prises par chaque coup).
longueurs_prises([], []).
longueurs_prises([coup(_, _, Prises)|Coups], [Nombre|Longueurs]) :-
    length(Prises, Nombre),
    longueurs_prises(Coups, Longueurs).

%Prédicat de filtre, utilisé par include/3. Il réussit si le coup prend exactement Longueur pièces.
prise_de_longueur(Longueur, coup(_, _, Prises)) :-
    length(Prises, Longueur).
