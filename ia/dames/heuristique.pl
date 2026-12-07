:- ensure_loaded('../../prolog/dames/regles.pl').

% Poids modifiables (dynamic : on peut les changer pour faire des tournois)
:- dynamic poids/2.
poids(pion,       100).   % valeur d'un pion
poids(dame,       300).   % une dame volante vaut environ 3 pions
poids(avancement,   3).   % points par rangée parcourue par un pion
poids(centre,       5).   % bonus pièce dans la zone centrale
poids(base,         4).   % bonus pion resté sur sa rangée de départ
poids(diagonale,   10).   % bonus dame sur la grande diagonale

valeur_victoire(50000).   % une défaite vaut -50000

% evaluer(+Plateau, +Couleur, -Valeur) : point de vue de Couleur (qui doit jouer)
evaluer(Plateau, Couleur, Valeur) :-
    coups_legaux(Plateau, Couleur, Coups),
    (   Coups == []
    ->  valeur_victoire(V), Valeur is -V
    ;   couleur_adverse(Couleur, Adverse),
        score_camp(Plateau, Couleur, ScoreCouleur),
        score_camp(Plateau, Adverse, ScoreAdverse),
        Valeur is ScoreCouleur - ScoreAdverse
    ).

% score_camp(+Plateau, +Couleur, -Score) : somme des valeurs des pièces du camp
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

% Pion : matériel + avancement + centre + rangée de base
valeur_piece(Piece, Couleur, Ligne, Colonne, Valeur) :-
    pion(Piece), !,
    poids(pion, Materiel),
    poids(avancement, PoidsAvancement),
    avancement(Couleur, Ligne, Avancement),
    bonus_centre(Ligne, Colonne, BonusCentre),
    bonus_base(Couleur, Ligne, BonusBase),
    Valeur is Materiel + PoidsAvancement * Avancement + BonusCentre + BonusBase.
% Dame : matériel + centre + grande diagonale
valeur_piece(_, _, Ligne, Colonne, Valeur) :-
    poids(dame, Materiel),
    bonus_centre(Ligne, Colonne, BonusCentre),
    bonus_diagonale(Ligne, Colonne, BonusDiagonale),
    Valeur is Materiel + BonusCentre + BonusDiagonale.

% rangées parcourues depuis la rangée de départ (0 au départ, 9 à la promotion)
avancement(blanc, Ligne, Rangees) :- taille_plateau(T), Rangees is T - Ligne.
avancement(noir,  Ligne, Rangees) :- Rangees is Ligne - 1.

% zone centrale : lignes 4..7 et colonnes 4..7
bonus_centre(Ligne, Colonne, Bonus) :-
    (   Ligne >= 4, Ligne =< 7, Colonne >= 4, Colonne =< 7
    ->  poids(centre, Bonus)
    ;   Bonus = 0
    ).

bonus_base(Couleur, Ligne, Bonus) :-
    (   ligne_de_base(Couleur, Ligne) -> poids(base, Bonus) ; Bonus = 0 ).
ligne_de_base(blanc, Ligne) :- taille_plateau(Ligne).
ligne_de_base(noir, 1).

% grande diagonale : les cases (1,1), (2,2), ..., (10,10)
bonus_diagonale(Ligne, Colonne, Bonus) :-
    (   Ligne =:= Colonne -> poids(diagonale, Bonus) ; Bonus = 0 ).