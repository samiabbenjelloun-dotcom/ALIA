% Point d'entree du menu : collecte la configuration, l'affiche, puis lance
% le squelette correspondant au mode de jeu choisi.
menu :-
    nl,
    write('=== Jeu de dames ==='), nl,
    write('1. Joueur VS IA'), nl,
    write('2. IA VS IA'), nl,
    write('3. Generation de parties multiples'), nl,
    lire_choix('Choisissez un mode de jeu.', 1, 3, Mode),
    configurer_mode(Mode).

% Associe chaque numero de niveau a son nom symbolique.
niveau_ia(1, random).
niveau_ia(2, facile).
niveau_ia(3, moyenne).
niveau_ia(4, difficile).

% Configure le mode Joueur VS IA, affiche le recapitulatif et lance le jeu.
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

% Configure le mode IA VS IA, affiche le recapitulatif et lance le jeu.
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

% Configure la generation de parties multiples et lance son squelette.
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

% Affiche les choix de niveau communs aux modes IA.
afficher_options_niveau :-
    write('1. Random'), nl,
    write('2. Facile'), nl,
    write('3. Moyenne'), nl,
    write('4. Difficile'), nl.

% Convertit le choix du mode Joueur VS IA en premier joueur symbolique.
premier_joueur(1, joueur).
premier_joueur(2, ia).

% Convertit le choix du mode IA VS IA en premier joueur symbolique.
premier_ia(1, ia1).
premier_ia(2, ia2).

% Convertit le choix du mode generation en premier joueur symbolique.
premier_generation(1, ia1).
premier_generation(2, ia2).
premier_generation(3, alternance).

% Lit un choix entier compris entre Minimum et Maximum et recommence
% proprement tant que la valeur saisie ne respecte pas ces bornes.
lire_choix(Question, Minimum, Maximum, Choix) :-
    repeat,
    nl,
    write(Question), nl,
    write('Entrez un nombre suivi d''un point (exemple : 1.).'), nl,
    write('Votre choix : '),
    read(Valeur),
    ( integer(Valeur),
      Valeur >= Minimum,
      Valeur =< Maximum ->
        Choix = Valeur,
        !
    ;
        write('Saisie invalide. Veuillez recommencer.'), nl,
        fail
    ).

% Lit un entier strictement positif et redemande la saisie si elle est invalide.
lire_entier_positif(Question, Nombre) :-
    repeat,
    nl,
    write(Question), nl,
    write('Entrez un entier strictement positif suivi d''un point (exemple : 3.).'), nl,
    write('Votre choix : '),
    read(Valeur),
    ( integer(Valeur),
      Valeur > 0 ->
        Nombre = Valeur,
        !
    ;
        write('Saisie invalide. Veuillez entrer un entier superieur a zero.'), nl,
        fail
    ).

% Squelette du lancement Joueur VS IA, a relier au moteur de jeu.
lancer_joueur_vs_ia(NiveauIA, PremierJoueur) :-
    write('Lancement Joueur VS IA : IA '),
    write(NiveauIA),
    write(', premier joueur '),
    write(PremierJoueur),
    write('.'), nl.

% Squelette du lancement IA VS IA, a relier au moteur de jeu.
lancer_ia_vs_ia(NiveauIA1, NiveauIA2, PremierJoueur) :-
    write('Lancement IA VS IA : IA 1 '),
    write(NiveauIA1),
    write(', IA 2 '),
    write(NiveauIA2),
    write(', premier joueur '),
    write(PremierJoueur),
    write('.'), nl.

% Squelette de la generation de parties multiples, a relier au moteur de jeu.
lancer_generation(NbParties, NiveauIA1, NiveauIA2, Premier) :-
    write('Lancement de '),
    write(NbParties),
    write(' parties : IA 1 '),
    write(NiveauIA1),
    write(', IA 2 '),
    write(NiveauIA2),
    write(', premier joueur '),
    write(Premier),
    write('.'), nl.
