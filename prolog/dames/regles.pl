% Charge la définition du plateau.
:- consult(plateau).

couleur(blanc).
couleur(noir).

% Associe chaque pièce à sa couleur.
couleur_piece(pion_blanc, blanc).
couleur_piece(dame_blanche, blanc).
couleur_piece(pion_noir, noir).
couleur_piece(dame_noire, noir).

% Donne la couleur adverse.
couleur_adverse(blanc, noir).
couleur_adverse(noir, blanc).

direction(-1, -1).
direction(-1, 1).
direction(1, -1).
direction(1, 1).

direction_colonne(-1).
direction_colonne(1).

% Les pions avancent vers l'avant, mais peuvent capturer dans les deux sens.
direction_avant(blanc, -1).
direction_avant(noir, 1).

% Les prises sont obligatoires. Seuls les chemins qui prennent le plus de pièces
% sont conservés. Un coup contient la position de départ et son chemin.

% Cherche les coups légaux pour la couleur demandée.
coups_legaux(Plateau, Couleur, Coups) :-
    % Vérifie que la couleur est valide.
    couleur(Couleur),
    !,
    % Cherche les prises possibles.
    findall(Coup, coup_avec_prise(Plateau, Couleur, Coup), Prises),
    % S'il n'y a pas de prise, cherche les déplacements simples.
    ( Prises == [] ->
        findall(Coup, coup_sans_prise(Plateau, Couleur, Coup), Coups)
    ;
    % Sinon, garde les prises qui capturent le plus de pièces.
        longueur_maximale(Prises, Maximum),
        garder_coups_maximaux(Prises, Maximum, Coups)
    ).

% Cherche les prises possibles pour chaque pièce de la couleur.
coup_avec_prise(Plateau, Couleur,
        coup(position(Ligne, Colonne), [Destination|Suite])) :-
    numero_case(Ligne),
    numero_case(Colonne),
    case_plateau(Plateau, position(Ligne, Colonne), Piece),
    couleur_piece(Piece, Couleur),
    prise_suivante(Plateau, Couleur, Piece,
        position(Ligne, Colonne), Destination, PlateauApresPrise),
    prises_suivantes(PlateauApresPrise, Couleur, Piece, Destination, Suite).

% Continue le chemin tant qu'une autre prise est possible.
prises_suivantes(Plateau, Couleur, Piece, Position, []) :-
    \+ prise_suivante(Plateau, Couleur, Piece, Position, _, _).
prises_suivantes(Plateau, Couleur, Piece, Position, [Destination|Suite]) :-
    prise_suivante(Plateau, Couleur, Piece,
        Position, Destination, PlateauApresPrise),
    prises_suivantes(PlateauApresPrise, Couleur, Piece, Destination, Suite).

% Applique une prise au plateau.
prise_suivante(Plateau, Couleur, Piece, Depart, Arrivee, NouveauPlateau) :-
    prise_elementaire(Plateau, Couleur, Piece, Depart, Arrivee, PiecePris),
    modifier_case(Plateau, Depart, case_vide, Plateau1),
    modifier_case(Plateau1, PiecePris, piece_prise, Plateau2),
    modifier_case(Plateau2, Arrivee, Piece, NouveauPlateau).

% Prise d'un pion.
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
% Prise d'une dame.
prise_elementaire(Plateau, Couleur, Piece, Depart, Arrivee, PiecePris) :-
    dame(Piece),
    direction(DeltaLigne, DeltaColonne),
    premiere_piece_adverse(Plateau, Couleur,
        Depart, DeltaLigne, DeltaColonne, PiecePris),
    case_vide_apres_piece(Plateau, PiecePris,
        DeltaLigne, DeltaColonne, Arrivee).

% Cherche la première pièce sur une diagonale.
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

% Cherche un déplacement simple pour chaque pièce de la couleur.
coup_sans_prise(Plateau, Couleur,
        coup(position(Ligne, Colonne), [position(LigneArrivee, ColonneArrivee)])) :-
    numero_case(Ligne),
    numero_case(Colonne),
    case_plateau(Plateau, position(Ligne, Colonne), Piece),
    couleur_piece(Piece, Couleur),
    deplacement_simple(Plateau, Couleur, Piece,
        position(Ligne, Colonne), position(LigneArrivee, ColonneArrivee)).

% Déplacement d'un pion vers une case voisine libre.
deplacement_simple(Plateau, Couleur, Piece,
        position(Ligne, Colonne), position(LigneArrivee, ColonneArrivee)) :-
    pion(Piece),
    direction_avant(Couleur, DeltaLigne),
    direction_colonne(DeltaColonne),
    LigneArrivee is Ligne + DeltaLigne,
    ColonneArrivee is Colonne + DeltaColonne,
    case_plateau(Plateau, position(LigneArrivee, ColonneArrivee), case_vide).
% Déplacement d'une dame sur une diagonale.
deplacement_simple(Plateau, _, Piece,
        position(Ligne, Colonne), position(LigneArrivee, ColonneArrivee)) :-
    dame(Piece),
    direction(DeltaLigne, DeltaColonne),
    case_vide_sur_diagonale(Plateau, Ligne, Colonne,
        DeltaLigne, DeltaColonne, LigneArrivee, ColonneArrivee).

% Parcourt une diagonale et propose chaque case libre comme destination.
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

% Donne les numéros de ligne et de colonne du plateau.
numero_case(Courant, Taille, Courant) :-
    Courant =< Taille.
numero_case(Courant, Taille, Numero) :-
    Courant < Taille,
    Suivant is Courant + 1,
    numero_case(Suivant, Taille, Numero).

% Lit la case à la position indiquée.
case_plateau(Plateau, position(Ligne, Colonne), Case) :-
    indice_case(position(Ligne, Colonne), Indice),
    element_liste(Plateau, Indice, Case).

indice_case(position(Ligne, Colonne), Indice) :-
    numero_case(Ligne),
    numero_case(Colonne),
    taille_plateau(Taille),
    Indice is (Ligne - 1) * Taille + Colonne.

% Lit l'élément à la position indiquée dans la liste.
element_liste([Tete|_], 1, Tete) :- !.
element_liste([_|Suite], Numero, Element) :-
    Numero > 1,
    NumeroSuivant is Numero - 1,
    element_liste(Suite, NumeroSuivant, Element).

% Remplace une case en créant un nouveau plateau.
modifier_case(Plateau, position(Ligne, Colonne), Case, NouveauPlateau) :-
    indice_case(position(Ligne, Colonne), Indice),
    modifier_element(Plateau, Indice, Case, NouveauPlateau).

modifier_element([_|Suite], 1, Element, [Element|Suite]) :- !.
modifier_element([Tete|Suite], Numero, Element, [Tete|NouvelleSuite]) :-
    Numero > 1,
    NumeroSuivant is Numero - 1,
    modifier_element(Suite, NumeroSuivant, Element, NouvelleSuite).

% Trouve le nombre maximal de prises parmi les chemins possibles.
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

% Garde tous les chemins qui atteignent ce maximum.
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

% Applique un coup légal et transforme un pion arrivé à la dernière rangée en dame.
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

% Applique chaque étape du chemin.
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

% Cherche une pièce adverse entre le départ et l'arrivée.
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

% Retire du plateau les pièces qui ont été prises.
nettoyer_plateau([], []).
nettoyer_plateau([piece_prise|Suite], [case_vide|NouvelleSuite]) :-
    nettoyer_plateau(Suite, NouvelleSuite).
nettoyer_plateau([Case|Suite], [Case|NouvelleSuite]) :-
    Case \== piece_prise,
    nettoyer_plateau(Suite, NouvelleSuite).

% Transforme un pion qui atteint la dernière rangée en dame.
piece_apres_coup(pion_blanc, position(1, _), dame_blanche) :- !.
piece_apres_coup(pion_noir, position(10, _), dame_noire) :- !.
piece_apres_coup(Piece, _, Piece).

coup_identique(Coup, [CoupLegal|_]) :-
    Coup == CoupLegal,
    !.
coup_identique(Coup, [_|Suite]) :-
    coup_identique(Coup, Suite).
