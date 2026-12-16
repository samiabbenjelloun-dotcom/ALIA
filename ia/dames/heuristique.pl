:- ensure_loaded('../../prolog/dames/regles.pl').

% Poids utilisés pour évaluer une position.
:- dynamic poids/2.
poids(pion,       100).   % Valeur d'un pion.
poids(dame,       300).   % Valeur d'une dame.
poids(avancement,   3).   % Bonus par rangée parcourue.
poids(centre,       5).   % Bonus pour une pièce au centre.
poids(base,         4).   % Bonus pour un pion sur sa rangée de départ.
poids(diagonale,   10).   % Bonus pour une dame sur la grande diagonale.

valeur_victoire(50000).   % Valeur utilisée pour une position perdue.

% Évalue le plateau du point de vue du joueur qui doit jouer.
evaluer(Plateau, Couleur, Valeur) :-
    coups_legaux(Plateau, Couleur, Coups),
    (   Coups == []
    ->  valeur_victoire(V), Valeur is -V
    ;   couleur_adverse(Couleur, Adverse),
        score_camp(Plateau, Couleur, ScoreCouleur),
        score_camp(Plateau, Adverse, ScoreAdverse),
        Valeur is ScoreCouleur - ScoreAdverse
    ).

% Additionne les valeurs des pièces d'une couleur.
score_camp(Plateau, Couleur, Score) :-
    findall(V,
            (   numero_case(Ligne),
                numero_case(Colonne),
                case_plateau(Plateau, position(Ligne, Colonne), Case),
                couleur_piece(Case, Couleur),
                valeur_piece(Case, Couleur, Ligne, Colonne, V)
            ),
            Valeurs),
    sum_list(Valeurs, Score).

% Évalue un pion selon sa position et son avancement.
valeur_piece(Piece, Couleur, Ligne, Colonne, Valeur) :-
    pion(Piece), !,
    poids(pion, Materiel),
    poids(avancement, PoidsAvancement),
    avancement(Couleur, Ligne, Avancement),
    bonus_centre(Ligne, Colonne, BonusCentre),
    bonus_base(Couleur, Ligne, BonusBase),
    Valeur is Materiel + PoidsAvancement * Avancement + BonusCentre + BonusBase.
% Évalue une dame selon sa position.
valeur_piece(_, _, Ligne, Colonne, Valeur) :-
    poids(dame, Materiel),
    bonus_centre(Ligne, Colonne, BonusCentre),
    bonus_diagonale(Ligne, Colonne, BonusDiagonale),
    Valeur is Materiel + BonusCentre + BonusDiagonale.

% Compte les rangées parcourues depuis la rangée de départ.
avancement(blanc, Ligne, Rangees) :- taille_plateau(T), Rangees is T - Ligne.
avancement(noir,  Ligne, Rangees) :- Rangees is Ligne - 1.

% Donne un bonus aux pièces situées au centre du plateau.
bonus_centre(Ligne, Colonne, Bonus) :-
    (   Ligne >= 4, Ligne =< 7, Colonne >= 4, Colonne =< 7
    ->  poids(centre, Bonus)
    ;   Bonus = 0
    ).

bonus_base(Couleur, Ligne, Bonus) :-
    (   ligne_de_base(Couleur, Ligne) -> poids(base, Bonus) ; Bonus = 0 ).
ligne_de_base(blanc, Ligne) :- taille_plateau(Ligne).
ligne_de_base(noir, 1).

% Donne un bonus aux dames sur la grande diagonale.
bonus_diagonale(Ligne, Colonne, Bonus) :-
    (   Ligne =:= Colonne -> poids(diagonale, Bonus) ; Bonus = 0 ).