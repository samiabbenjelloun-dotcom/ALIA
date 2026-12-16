taille_plateau(10).
nombre_pions_initial(20).

% Le plateau est stocké dans une liste, ligne par ligne.
% Les cases jouables commencent en haut à gauche sur les lignes impaires.
% Les noirs commencent en haut du plateau; les blancs jouent en premier.
plateau_initial([
    pion_noir, case_claire, pion_noir, case_claire, pion_noir, case_claire, pion_noir, case_claire, pion_noir, case_claire,
    case_claire, pion_noir, case_claire, pion_noir, case_claire, pion_noir, case_claire, pion_noir, case_claire, pion_noir,
    pion_noir, case_claire, pion_noir, case_claire, pion_noir, case_claire, pion_noir, case_claire, pion_noir, case_claire,
    case_claire, pion_noir, case_claire, pion_noir, case_claire, pion_noir, case_claire, pion_noir, case_claire, pion_noir,
    case_vide, case_claire, case_vide, case_claire, case_vide, case_claire, case_vide, case_claire, case_vide, case_claire,
    case_claire, case_vide, case_claire, case_vide, case_claire, case_vide, case_claire, case_vide, case_claire, case_vide,
    pion_blanc, case_claire, pion_blanc, case_claire, pion_blanc, case_claire, pion_blanc, case_claire, pion_blanc, case_claire,
    case_claire, pion_blanc, case_claire, pion_blanc, case_claire, pion_blanc, case_claire, pion_blanc, case_claire, pion_blanc,
    pion_blanc, case_claire, pion_blanc, case_claire, pion_blanc, case_claire, pion_blanc, case_claire, pion_blanc, case_claire,
    case_claire, pion_blanc, case_claire, pion_blanc, case_claire, pion_blanc, case_claire, pion_blanc, case_claire, pion_blanc
]).

afficher_plateau(Plateau) :-
    write('      A B C D E F G H I J'),
    nl,
    afficher_lignes(Plateau, 1).

afficher_lignes([], _).
afficher_lignes(Plateau, NumeroLigne) :-
    taille_plateau(Taille),
    prendre_cases(Taille, Plateau, Ligne, Suite),
    ( NumeroLigne < 10 -> write('  ') ; write(' ') ),
    write(NumeroLigne),
    write(' |'),
    afficher_cases(Ligne),
    nl,
    LigneSuivante is NumeroLigne + 1,
    afficher_lignes(Suite, LigneSuivante).

prendre_cases(0, Suite, [], Suite) :- !.
prendre_cases(Nombre, [Case|Suite], [Case|Ligne], Reste) :-
    Nombre > 0,
    NombreSuivant is Nombre - 1,
    prendre_cases(NombreSuivant, Suite, Ligne, Reste).

afficher_cases([]).
afficher_cases([Case|Cases]) :-
    afficher_case(Case),
    afficher_cases(Cases).

% Les cases claires ne sont pas jouables.
afficher_case(case_claire) :- write(' -').
% Les cases vides n'affichent aucune pièce.
afficher_case(case_vide) :- write('  ').
afficher_case(pion_blanc) :- write(' b').
afficher_case(pion_noir) :- write(' n').
afficher_case(dame_blanche) :- write(' B').
afficher_case(dame_noire) :- write(' N').
