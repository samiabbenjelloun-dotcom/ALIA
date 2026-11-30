% Charge les prédicats du fichier plateau.pl (comme taille_plateau/1 et plateau_initial/1)
:- consult(plateau).

couleur(blanc).
couleur(noir).

% couleur_piece associe chaque pion ou dame à son camp
couleur_piece(pion_blanc, blanc).
couleur_piece(dame_blanche, blanc).
couleur_piece(pion_noir, noir).
couleur_piece(dame_noire, noir).

% indiquer ladversaire dune couleur
couleur_adverse(blanc, noir).
couleur_adverse(noir, blanc).

direction(-1, -1).
direction(-1, 1).
direction(1, -1).
direction(1, 1).

direction_colonne(-1).
direction_colonne(1).

% precise dans quel sens avance un pion : les blancs vers les lignes plus petites 
% et les noirs vers les lignes plus grandes
% les pions peuvent toutefois capturer dans les quatre directions 
direction_avant(blanc, -1).
direction_avant(noir, 1).

% Une prise est obligatoire et seules les prises du plus grand nombre de
% pieces sont conservees. Un coup est coup(position(Ligne, Colonne), Chemin).

% on lui donne letat actuel du plateau et la couleur du joueur 
% elle retourne la liste des actions autorisees
coups_legaux(Plateau, Couleur, Coups) :-
    % verifie que la couleur est blanc ou noir
    couleur(Couleur),
    !,
    % rassemble TOUTES les prises possibles, pour toutes les pieces du camp
    findall(Coup, coup_avec_prise(Plateau, Couleur, Coup), Prises),
    % si la liste Prises est vide, le predicat cherche les deplacements simples
    ( Prises == [] ->
        findall(Coup, coup_sans_prise(Plateau, Couleur, Coup), Coups)
    ;
    % sinon, il calcule le plus grand nombre de pieces capturables et ne garde que 
    % les coups qui atteignent ce maximum
        longueur_maximale(Prises, Maximum),
        garder_coups_maximaux(Prises, Maximum, Coups)
    ).

% construction dune prise
% coup_avec_prise parcourt les lignes et colonnes, trouve une piece de la couleur
% demandee, puis cherche une prise possible avec elle 
coup_avec_prise(Plateau, Couleur,
        coup(position(Ligne, Colonne), [Destination|Suite])) :-
    numero_case(Ligne),
    numero_case(Colonne),
    case_plateau(Plateau, position(Ligne, Colonne), Piece),
    couleur_piece(Piece, Couleur),
    prise_suivante(Plateau, Couleur, Piece,
        position(Ligne, Colonne), Destination, PlateauApresPrise),
    prises_suivantes(PlateauApresPrise, Couleur, Piece, Destination, Suite).

% explore la suite du chemin recursivement 
prises_suivantes(Plateau, Couleur, Piece, Position, []) :-
% le \+ signifie ici que Prolog ne peut pas prouver quune prise suivante existe
    \+ prise_suivante(Plateau, Couleur, Piece, Position, _, _).
prises_suivantes(Plateau, Couleur, Piece, Position, [Destination|Suite]) :-
    prise_suivante(Plateau, Couleur, Piece,
        Position, Destination, PlateauApresPrise),
    prises_suivantes(PlateauApresPrise, Couleur, Piece, Destination, Suite).

% effectue une prise dans un plateau elementaire
prise_suivante(Plateau, Couleur, Piece, Depart, Arrivee, NouveauPlateau) :-
    prise_elementaire(Plateau, Couleur, Piece, Depart, Arrivee, PiecePris),
    modifier_case(Plateau, Depart, case_vide, Plateau1),
    modifier_case(Plateau1, PiecePris, piece_prise, Plateau2),
    modifier_case(Plateau2, Arrivee, Piece, NouveauPlateau).

% prise_elementaire pour un pion et pour une dame  
prise_elementaire(Plateau, Couleur, Piece,
        position(Ligne, Colonne), position(LigneArrivee, ColonneArrivee),
        position(LignePrise, ColonnePrise)) :-
    pion(Piece),
    direction(DeltaLigne, DeltaColonne),
    LignePrise is Ligne + DeltaLigne,
    ColonnePrise is Colonne + DeltaColonne,
    LigneArrivee is Ligne + 2 * DeltaLigne,
    ColonneArrivee is Colonne + 2 * DeltaColonne,
    case_plateau(Plateau, position(LignePrise, ColonnePrise), PieceAdverse),
    piece_adverse(PieceAdverse, Couleur),
    case_plateau(Plateau, position(LigneArrivee, ColonneArrivee), case_vide).
prise_elementaire(Plateau, Couleur, Piece, Depart, Arrivee, PiecePris) :-
    dame(Piece),
    direction(DeltaLigne, DeltaColonne),
    premiere_piece_adverse(Plateau, Couleur,
        Depart, DeltaLigne, DeltaColonne, PiecePris),
    case_vide_apres_piece(Plateau, PiecePris,
        DeltaLigne, DeltaColonne, Arrivee).

% avance sur une diagonale jusqua rencontrer la premiere piece 
% Si elle est adverse, case_vide_apres_piece/5 énumère les cases libres derrière : 
% chacune peut être une destination de prise.
premiere_piece_adverse(Plateau, Couleur,
        position(Ligne, Colonne), DeltaLigne, DeltaColonne, PiecePris) :-
    LigneSuivante is Ligne + DeltaLigne,
    ColonneSuivante is Colonne + DeltaColonne,
    case_plateau(Plateau, position(LigneSuivante, ColonneSuivante), Case),
    ( Case == case_vide ->
        premiere_piece_adverse(Plateau, Couleur,
            position(LigneSuivante, ColonneSuivante),
            DeltaLigne, DeltaColonne, PiecePris)
    ;
        piece_adverse(Case, Couleur),
        PiecePris = position(LigneSuivante, ColonneSuivante)
    ).

case_vide_apres_piece(Plateau,
        position(Ligne, Colonne), DeltaLigne, DeltaColonne, Arrivee) :-
    LigneSuivante is Ligne + DeltaLigne,
    ColonneSuivante is Colonne + DeltaColonne,
    case_plateau(Plateau, position(LigneSuivante, ColonneSuivante), case_vide),
    ( Arrivee = position(LigneSuivante, ColonneSuivante)
    ;
        case_vide_apres_piece(Plateau,
            position(LigneSuivante, ColonneSuivante),
            DeltaLigne, DeltaColonne, Arrivee)
    ).

% parcourt le plateau à la recherche des pièces du joueur, puis appelle deplacement_simple
coup_sans_prise(Plateau, Couleur,
        coup(position(Ligne, Colonne), [position(LigneArrivee, ColonneArrivee)])) :-
    numero_case(Ligne),
    numero_case(Colonne),
    case_plateau(Plateau, position(Ligne, Colonne), Piece),
    couleur_piece(Piece, Couleur),
    deplacement_simple(Plateau, Couleur, Piece,
        position(Ligne, Colonne), position(LigneArrivee, ColonneArrivee)).

% pour un pion, direction_avant fournit son sens de deplacement et 
% direction_colonne les deux diagonales possibles 
% la destination doit etre case_vide 
deplacement_simple(Plateau, Couleur, Piece,
        position(Ligne, Colonne), position(LigneArrivee, ColonneArrivee)) :-
    pion(Piece),
    direction_avant(Couleur, DeltaLigne),
    direction_colonne(DeltaColonne),
    LigneArrivee is Ligne + DeltaLigne,
    ColonneArrivee is Colonne + DeltaColonne,
    case_plateau(Plateau, position(LigneArrivee, ColonneArrivee), case_vide).
% pour une dame, les quatre directions sont essayées 
deplacement_simple(Plateau, _, Piece,
        position(Ligne, Colonne), position(LigneArrivee, ColonneArrivee)) :-
    dame(Piece),
    direction(DeltaLigne, DeltaColonne),
    case_vide_sur_diagonale(Plateau, Ligne, Colonne,
        DeltaLigne, DeltaColonne, LigneArrivee, ColonneArrivee).

% avance recursivement tant que les cases sont libres et propose chacune delles comme destination 
case_vide_sur_diagonale(Plateau, Ligne, Colonne,
        DeltaLigne, DeltaColonne, LigneArrivee, ColonneArrivee) :-
    LigneSuivante is Ligne + DeltaLigne,
    ColonneSuivante is Colonne + DeltaColonne,
    case_plateau(Plateau, position(LigneSuivante, ColonneSuivante), case_vide),
    ( LigneArrivee = LigneSuivante,
      ColonneArrivee = ColonneSuivante
    ;
      case_vide_sur_diagonale(Plateau, LigneSuivante, ColonneSuivante,
          DeltaLigne, DeltaColonne, LigneArrivee, ColonneArrivee)
    ).

piece_adverse(Piece, Couleur) :-
    couleur_piece(Piece, CouleurPiece),
    couleur_adverse(Couleur, CouleurPiece).

pion(pion_blanc).
pion(pion_noir).

dame(dame_blanche).
dame(dame_noire).

numero_case(Numero) :-
    taille_plateau(Taille),
    numero_case(1, Taille, Numero).

% génère les numéros de 1 à la taille du plateau, ici 10.
numero_case(Courant, Taille, Courant) :-
    Courant =< Taille.
numero_case(Courant, Taille, Numero) :-
    Courant < Taille,
    Suivant is Courant + 1,
    numero_case(Suivant, Taille, Numero).

% lit la case à une position telle que position(7, 3)
case_plateau(Plateau, position(Ligne, Colonne), Case) :-
    element_liste(Plateau, Ligne, Cases),
    element_liste(Cases, Colonne, Case).

% descend récursivement dans une liste pour obtenir son élément numéro 1, 2, etc.
element_liste([Tete|_], 1, Tete) :- !.
element_liste([_|Suite], Numero, Element) :-
    Numero > 1,
    NumeroSuivant is Numero - 1,
    element_liste(Suite, NumeroSuivant, Element).

% modifier_case/4 et modifier_element/4 reconstruisent les listes pour remplacer une case. 
% Elles ne modifient pas le plateau d’origine : elles produisent une nouvelle liste.

modifier_case(Plateau, position(Ligne, Colonne), Case, NouveauPlateau) :-
    element_liste(Plateau, Ligne, Cases),
    modifier_element(Cases, Colonne, Case, NouvellesCases),
    modifier_element(Plateau, Ligne, NouvellesCases, NouveauPlateau).

modifier_element([_|Suite], 1, Element, [Element|Suite]) :- !.
modifier_element([Tete|Suite], Numero, Element, [Tete|NouvelleSuite]) :-
    Numero > 1,
    NumeroSuivant is Numero - 1,
    modifier_element(Suite, NumeroSuivant, Element, NouvelleSuite).

% longueur_liste/2 compte récursivement le nombre de destinations dans un chemin. 
% Comme chaque destination correspond à une prise, cette longueur donne le nombre de 
% pièces prises.
% trouve la plus grande longueur parmi les séquences possibles.
longueur_maximale([Coup|Suite], Maximum) :-
    Coup = coup(_, Chemin),
    longueur_liste(Chemin, Longueur),
    longueur_maximale(Suite, MaximumSuite),
    ( Longueur > MaximumSuite ->
        Maximum = Longueur
    ;
        Maximum = MaximumSuite
    ).
longueur_maximale([], 0).

% filtre ensuite la liste en conservant toutes les séquences de cette longueur. 
% S’il y a plusieurs prises maximales (de meme valeur), elles restent toutes disponibles.
garder_coups_maximaux([], _, []).
garder_coups_maximaux([Coup|Suite], Maximum, Coups) :-
    Coup = coup(_, Chemin),
    longueur_liste(Chemin, Longueur),
    garder_coups_maximaux(Suite, Maximum, CoupsSuite),
    ( Longueur =:= Maximum ->
        Coups = [Coup|CoupsSuite]
    ;
        Coups = CoupsSuite
    ).

longueur_liste([], 0).
longueur_liste([_|Suite], Longueur) :-
    longueur_liste(Suite, LongueurSuite),
    Longueur is LongueurSuite + 1.

% Applique un coup legal et promeut un pion arrive sur la ligne adverse.
appliquer_coup(Plateau, Coup, NouveauPlateau) :-
    Coup = coup(Depart, Chemin),
    Chemin = [_|_],
    case_plateau(Plateau, Depart, Piece),
    couleur_piece(Piece, Couleur),
    coups_legaux(Plateau, Couleur, CoupsLegaux),
    coup_identique(Coup, CoupsLegaux),
    appliquer_chemin(Plateau, Couleur, Depart, Piece, Chemin,
        PlateauAvecPrises, PositionFinale),
    nettoyer_plateau(PlateauAvecPrises, PlateauNettoye),
    piece_apres_coup(Piece, PositionFinale, PieceFinal),
    modifier_case(PlateauNettoye, PositionFinale, PieceFinal, NouveauPlateau),
    !.

% déplace la pièce destination après destination. 
appliquer_chemin(Plateau, _, Position, _, [], Plateau, Position).
appliquer_chemin(Plateau, Couleur, Position, Piece,
        [Destination|Suite], NouveauPlateau, PositionFinale) :-
    ( piece_capturee_sur_trajet(Plateau, Couleur, Position, Destination, PiecePris) ->
        modifier_case(Plateau, Position, case_vide, Plateau1),
        modifier_case(Plateau1, PiecePris, piece_prise, Plateau2)
    ;
        modifier_case(Plateau, Position, case_vide, Plateau2)
    ),
    modifier_case(Plateau2, Destination, Piece, Plateau3),
    appliquer_chemin(Plateau3, Couleur, Destination, Piece, Suite,
        NouveauPlateau, PositionFinale).

% cherche si une pièce adverse se trouve entre deux positions : 
% cela distingue une prise d’un déplacement simple.
piece_capturee_sur_trajet(Plateau, Couleur, Depart, Arrivee, PiecePris) :-
    direction_diagonale(Depart, Arrivee, DeltaLigne, DeltaColonne),
    premiere_piece_adverse_avant(Plateau, Couleur, Depart, Arrivee,
        DeltaLigne, DeltaColonne, PiecePris).

premiere_piece_adverse_avant(Plateau, Couleur,
        position(Ligne, Colonne), position(LigneArrivee, ColonneArrivee),
        DeltaLigne, DeltaColonne, PiecePris) :-
    LigneSuivante is Ligne + DeltaLigne,
    ColonneSuivante is Colonne + DeltaColonne,
    ( LigneSuivante =:= LigneArrivee,
      ColonneSuivante =:= ColonneArrivee
    ->
        fail
    ;
        case_plateau(Plateau, position(LigneSuivante, ColonneSuivante), Case),
        ( Case == case_vide ->
            premiere_piece_adverse_avant(Plateau, Couleur,
                position(LigneSuivante, ColonneSuivante),
                position(LigneArrivee, ColonneArrivee),
                DeltaLigne, DeltaColonne, PiecePris)
        ;
            piece_adverse(Case, Couleur),
            PiecePris = position(LigneSuivante, ColonneSuivante)
        )
    ).

direction_diagonale(position(Ligne, Colonne), position(LigneArrivee, ColonneArrivee),
        DeltaLigne, DeltaColonne) :-
    DistanceLigne is abs(LigneArrivee - Ligne),
    DistanceColonne is abs(ColonneArrivee - Colonne),
    DistanceLigne =:= DistanceColonne,
    DistanceLigne > 0,
    ( LigneArrivee > Ligne -> DeltaLigne = 1 ; DeltaLigne = -1 ),
    ( ColonneArrivee > Colonne -> DeltaColonne = 1 ; DeltaColonne = -1 ).

% nettoyer_plateau/2 et nettoyer_cases/2 remplacent chaque marqueur piece_prise par case_vide

nettoyer_plateau([], []).
nettoyer_plateau([Cases|Suite], [NouvellesCases|NouvelleSuite]) :-
    nettoyer_cases(Cases, NouvellesCases),
    nettoyer_plateau(Suite, NouvelleSuite).

nettoyer_cases([], []).
nettoyer_cases([piece_prise|Suite], [case_vide|NouvelleSuite]) :-
    nettoyer_cases(Suite, NouvelleSuite).
nettoyer_cases([Case|Suite], [Case|NouvelleSuite]) :-
    Case \== piece_prise,
    nettoyer_cases(Suite, NouvelleSuite).

% transforme un pion blanc arrivé ligne 1 en dame_blanche, 
% ou un pion noir arrivé ligne 10 en dame_noire
piece_apres_coup(pion_blanc, position(1, _), dame_blanche) :- !.
piece_apres_coup(pion_noir, position(10, _), dame_noire) :- !.
piece_apres_coup(Piece, _, Piece).

coup_identique(Coup, [CoupLegal|_]) :-
    Coup == CoupLegal,
    !.
coup_identique(Coup, [_|Suite]) :-
    coup_identique(Coup, Suite).
