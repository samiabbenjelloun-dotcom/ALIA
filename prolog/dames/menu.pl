% Demande les options du menu puis lance le mode choisi.
:- consult('partie.pl').

menu :-
    nl,
    write('=== Jeu de dames ==='), nl,
    write('1. Joueur VS IA'), nl,
    write('2. IA VS IA'), nl,
    write('3. Generation de parties multiples'), nl,
    lire_choix('Choisissez un mode de jeu.', 1, 3, Mode),
    configurer_mode(Mode).

% Associe chaque numéro au niveau d'IA correspondant.
niveau_ia(1, random).
niveau_ia(2, facile).
niveau_ia(3, moyenne).
niveau_ia(4, difficile).

% Configure et lance une partie entre le joueur et une IA.
configurer_mode(1) :-
    nl,
    write('Niveau de l''IA :'), nl,
    afficher_options_niveau,
    lire_choix('Choisissez le niveau de l''IA.', 1, 4, ChoixNiveau),
    niveau_ia(ChoixNiveau, NiveauIA),
    nl,
    write('Qui commence ?'), nl,
    write('1. Joueur'), nl,
    write('2. IA'), nl,
    lire_choix('Choisissez le premier joueur.', 1, 2, ChoixPremier),
    premier_joueur(ChoixPremier, PremierJoueur),
    nl,
    write('=== Recapitulatif ==='), nl,
    write('Mode : Joueur VS IA'), nl,
    write('Niveau de l''IA : '), write(NiveauIA), nl,
    write('Premier joueur : '), write(PremierJoueur), nl,
    lancer_joueur_vs_ia(NiveauIA, PremierJoueur).

% Configure et lance une partie entre deux IA.
configurer_mode(2) :-
    nl,
    write('Niveau de l''IA 1 :'), nl,
    afficher_options_niveau,
    lire_choix('Choisissez le niveau de l''IA 1.', 1, 4, ChoixNiveau1),
    niveau_ia(ChoixNiveau1, NiveauIA1),
    nl,
    write('Niveau de l''IA 2 :'), nl,
    afficher_options_niveau,
    lire_choix('Choisissez le niveau de l''IA 2.', 1, 4, ChoixNiveau2),
    niveau_ia(ChoixNiveau2, NiveauIA2),
    nl,
    write('Qui commence ?'), nl,
    write('1. IA 1'), nl,
    write('2. IA 2'), nl,
    lire_choix('Choisissez le premier joueur.', 1, 2, ChoixPremier),
    premier_ia(ChoixPremier, PremierJoueur),
    nl,
    write('=== Recapitulatif ==='), nl,
    write('Mode : IA VS IA'), nl,
    write('Niveau de l''IA 1 : '), write(NiveauIA1), nl,
    write('Niveau de l''IA 2 : '), write(NiveauIA2), nl,
    write('Premier joueur : '), write(PremierJoueur), nl,
    lancer_ia_vs_ia(NiveauIA1, NiveauIA2, PremierJoueur).

% Configure et lance la simulation de plusieurs parties.
configurer_mode(3) :-
    nl,
    lire_entier_positif('Combien de parties faut-il simuler ?', NbParties),
    nl,
    write('Niveau de l''IA 1 :'), nl,
    afficher_options_niveau,
    lire_choix('Choisissez le niveau de l''IA 1.', 1, 4, ChoixNiveau1),
    niveau_ia(ChoixNiveau1, NiveauIA1),
    nl,
    write('Niveau de l''IA 2 :'), nl,
    afficher_options_niveau,
    lire_choix('Choisissez le niveau de l''IA 2.', 1, 4, ChoixNiveau2),
    niveau_ia(ChoixNiveau2, NiveauIA2),
    nl,
    write('Qui commence ?'), nl,
    write('1. IA 1'), nl,
    write('2. IA 2'), nl,
    write('3. Alternance'), nl,
    lire_choix('Choisissez le premier joueur ou l''alternance.', 1, 3, ChoixPremier),
    premier_generation(ChoixPremier, Premier),
    nl,
    write('=== Recapitulatif ==='), nl,
    write('Mode : Generation de parties multiples'), nl,
    write('Nombre de parties : '), write(NbParties), nl,
    write('Niveau de l''IA 1 : '), write(NiveauIA1), nl,
    write('Niveau de l''IA 2 : '), write(NiveauIA2), nl,
    write('Premier joueur : '), write(Premier), nl,
    lancer_generation(NbParties, NiveauIA1, NiveauIA2, Premier).

% Affiche les niveaux disponibles.
afficher_options_niveau :-
    write('1. Random'), nl,
    write('2. Facile'), nl,
    write('3. Moyenne'), nl,
    write('4. Difficile'), nl.

% Convertit le choix du premier joueur en valeur interne.
premier_joueur(1, joueur).
premier_joueur(2, ia).

% Convertit le choix de l'IA qui commence en valeur interne.
premier_ia(1, ia1).
premier_ia(2, ia2).

% Convertit le choix du premier joueur en valeur interne.
premier_generation(1, ia1).
premier_generation(2, ia2).
premier_generation(3, alternance).

% Redemande un nombre tant que le choix n'est pas compris entre les bornes.
lire_choix(Question, Minimum, Maximum, Choix) :-
    repeat,
    nl,
    write(Question), nl,
    write('Entrez un nombre suivi d''un point (exemple : 1.).'), nl,
    write('Votre choix : '),
    read(Valeur),
    read_line_to_string(user_input, _),
    ( integer(Valeur),
      Valeur >= Minimum,
      Valeur =< Maximum ->
        Choix = Valeur,
        !
    ;
        write('Saisie invalide. Veuillez recommencer.'), nl,
        fail
    ).

% Redemande un nombre tant que la saisie n'est pas positive.
lire_entier_positif(Question, Nombre) :-
    repeat,
    nl,
    write(Question), nl,
    write('Entrez un entier strictement positif suivi d''un point (exemple : 3.).'), nl,
    write('Votre choix : '),
    read(Valeur),
    read_line_to_string(user_input, _),
    ( integer(Valeur),
      Valeur > 0 ->
        Nombre = Valeur,
        !
    ;
        write('Saisie invalide. Veuillez entrer un entier superieur a zero.'), nl,
        fail
    ).

% Lance une partie entre le joueur et une IA.
lancer_joueur_vs_ia(NiveauIA, PremierJoueur) :-
    lancer_partie_joueur_ia(NiveauIA, PremierJoueur).

% Lance une partie entre deux IA.
lancer_ia_vs_ia(NiveauIA1, NiveauIA2, PremierJoueur) :-
    lancer_partie_ia_ia(NiveauIA1, NiveauIA2, PremierJoueur).

% Lance la simulation demandée.
lancer_generation(NbParties, NiveauIA1, NiveauIA2, Premier) :-
    lancer_simulation(NbParties, NiveauIA1, NiveauIA2, Premier).
