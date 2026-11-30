taille_plateau(10).
nombre_pions_initial(20).

% Les lignes sont ordonnées de haut en bas et les colonnes de gauche à droite.
% case_claire désigne une case non jouable; case_vide, une case jouable libre.
% Chaque joueur commence avec 20 pions sur les quatre premières ou dernières lignes.
plateau_initial([
    [case_claire, pion_blanc, case_claire, pion_blanc, case_claire, pion_blanc, case_claire, pion_blanc, case_claire, pion_blanc],
    [pion_blanc, case_claire, pion_blanc, case_claire, pion_blanc, case_claire, pion_blanc, case_claire, pion_blanc, case_claire],
    [case_claire, pion_blanc, case_claire, pion_blanc, case_claire, pion_blanc, case_claire, pion_blanc, case_claire, pion_blanc],
    [pion_blanc, case_claire, pion_blanc, case_claire, pion_blanc, case_claire, pion_blanc, case_claire, pion_blanc, case_claire],
    [case_claire, case_vide, case_claire, case_vide, case_claire, case_vide, case_claire, case_vide, case_claire, case_vide],
    [case_vide, case_claire, case_vide, case_claire, case_vide, case_claire, case_vide, case_claire, case_vide, case_claire],
    [case_claire, pion_noir, case_claire, pion_noir, case_claire, pion_noir, case_claire, pion_noir, case_claire, pion_noir],
    [pion_noir, case_claire, pion_noir, case_claire, pion_noir, case_claire, pion_noir, case_claire, pion_noir, case_claire],
    [case_claire, pion_noir, case_claire, pion_noir, case_claire, pion_noir, case_claire, pion_noir, case_claire, pion_noir],
    [pion_noir, case_claire, pion_noir, case_claire, pion_noir, case_claire, pion_noir, case_claire, pion_noir, case_claire]
]).

afficher_plateau(Plateau) :-
    write('     1 2 3 4 5 6 7 8 9 10'),
    nl,
    afficher_lignes(Plateau, 1).

afficher_lignes([], _).
afficher_lignes([Ligne|Lignes], NumeroLigne) :-
    ( NumeroLigne < 10 -> write(' ') ; true ),
    write(NumeroLigne),
    write(' | '),
    afficher_cases(Ligne),
    nl,
    LigneSuivante is NumeroLigne + 1,
    afficher_lignes(Lignes, LigneSuivante).

afficher_cases([]).
afficher_cases([Case|Cases]) :-
    afficher_case(Case),
    afficher_cases(Cases).

% Tu ne peux pas jouer sur les cases claires.
afficher_case(case_claire) :- write('- ').
% Tu peux uniquement jouer sur les cases vides.
afficher_case(case_vide) :- write('. ').
afficher_case(pion_blanc) :- write('b ').
afficher_case(pion_noir) :- write('n ').
afficher_case(dame_blanche) :- write('B ').
afficher_case(dame_noire) :- write('N ').
