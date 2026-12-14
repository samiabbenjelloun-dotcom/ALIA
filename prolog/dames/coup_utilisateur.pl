:- consult(regles).

% Le coup retourne est un element de la liste des coups legaux.
coup_utilisateur(Plateau, Couleur, Coup) :-
    coups_legaux(Plateau, Couleur, CoupsLegaux),
    ( CoupsLegaux == [] ->
        write('Aucun coup legal pour ce joueur.'),
        nl,
        fail
    ;
        afficher_contexte_coups(Plateau, CoupsLegaux),
        saisir_coup(CoupsLegaux, Coup)
    ).

% Affiche les prises obligatoires ou les pieces pouvant bouger.
afficher_contexte_coups(Plateau, CoupsLegaux) :-
    include_coups_avec_prise(Plateau, CoupsLegaux, Prises),
    ( Prises == [] ->
        pieces_de_coups(CoupsLegaux, Pieces),
        sort(Pieces, PiecesUniques),
        nl,
        write('Coups possibles depuis : '),
        afficher_cases_texte(PiecesUniques),
        nl
    ;
        pieces_de_coups(Prises, Pieces),
        sort(Pieces, PiecesUniques),
        nl,
        write('Prise obligatoire'),
        ( PiecesUniques = [_] ->
            write(' avec ')
        ;
            write(' ; pieces pouvant capturer : ')
        ),
        afficher_cases_texte(PiecesUniques),
        nl
    ).

include_coups_avec_prise(_, [], []).
include_coups_avec_prise(Plateau, [Coup|Suite], Prises) :-
    include_coups_avec_prise(Plateau, Suite, PrisesSuite),
    ( coup_est_prise(Coup)
    ->
        Prises = [Coup|PrisesSuite]
    ;
        Prises = PrisesSuite
    ).

coup_est_prise(coup(position(Ligne, Colonne), [position(LigneArrivee, ColonneArrivee)|_])) :-
    ( abs(LigneArrivee - Ligne) > 1
    ;
      abs(ColonneArrivee - Colonne) > 1
    ).

pieces_de_coups([], []).
pieces_de_coups([coup(Position, _)|Suite], [Position|PositionsSuite]) :-
    pieces_de_coups(Suite, PositionsSuite).

afficher_cases_texte([]).
afficher_cases_texte([Position]) :-
    position_vers_case(Position, Case),
    write(Case).
afficher_cases_texte([Position|Suite]) :-
    Suite = [_|_],
    position_vers_case(Position, Case),
    write(Case),
    write(', '),
    afficher_cases_texte(Suite).

afficher_coup_texte(coup(Depart, Chemin)) :-
    position_vers_case(Depart, CaseDepart),
    write(CaseDepart),
    afficher_chemin_texte(Chemin).

afficher_chemin_texte([]).
afficher_chemin_texte([Position|Suite]) :-
    write('-'),
    position_vers_case(Position, Case),
    write(Case),
    afficher_chemin_texte(Suite).

% Demande au joueur de saisir un coup en notation echiquier.
saisir_coup(CoupsLegaux, Coup) :-
    write('Entrez la case de depart puis les cases d''arrivee,'),
    write(' separees par des tirets.'), nl,
    write('Exemple : C7-D6 pour un deplacement simple.'), nl,
    write('Pour une rafle, indiquez chaque arrivee : C7-E5-G3.'), nl,
    repeat,
    write('Votre coup : '),
    read_line_to_string(user_input, Saisie),
    ( Saisie == end_of_file ->
        write('Fin de la saisie.'), nl,
        !,
        fail
    ;
        normalize_space(string(SaisieNettoyee), Saisie),
        traiter_saisie(SaisieNettoyee, CoupsLegaux, Coup)
    ).

traiter_saisie("", _, _) :-
    !,
    fail.
traiter_saisie(Saisie, CoupsLegaux, Coup) :-
    normaliser_saisie(Saisie, CoupCandidate),
    coup_identique(CoupCandidate, CoupsLegaux),
    !,
    Coup = CoupCandidate.
traiter_saisie(_, _, _) :-
    write('Coup invalide ou illegal. Reessayez.'), nl,
    fail.

% Convertit "C7-D6", "C7 D6" ou "c7-e5-c3" en structure Coup.
normaliser_saisie(Saisie, Coup) :-
    string_upper(Saisie, SaisieNormalisee),
    split_string(SaisieNormalisee, " -\t\r\n", " -\t\r\n", Cases),
    Cases = [DepartString|DestinationStrings],
    DestinationStrings = [_|_],
    atom_string(Depart, DepartString),
    case_vers_position(Depart, DepartPosition),
    maplist(case_string_vers_position, DestinationStrings, Destinations),
    Coup = coup(DepartPosition, Destinations).

case_string_vers_position(CaseString, Position) :-
    atom_string(Case, CaseString),
    case_vers_position(Case, Position).

% Convertit A1-J10 et retourne sa position interne.
case_vers_position(Case, position(Ligne, Colonne)) :-
    sub_atom(Case, 0, 1, _, LettreColonne),
    atom_codes(LettreColonne, [CodeLettre]),
    CodeLettre >= 65,
    CodeLettre =< 74,
    atom_length(Case, Longueur),
    LongueurChiffres is Longueur - 1,
    sub_atom(Case, 1, LongueurChiffres, 0, ChiffresAtom),
    atom_number(ChiffresAtom, Ligne),
    Ligne >= 1,
    Ligne =< 10,
    Colonne is CodeLettre - 64.

% Convertit une position interne en notation lisible.
position_vers_case(position(Ligne, Colonne), Case) :-
    Colonne >= 1,
    Colonne =< 10,
    Ligne >= 1,
    Ligne =< 10,
    CodeLettre is Colonne + 64,
    char_code(Lettre, CodeLettre),
    atom_concat(Lettre, Ligne, Case).
