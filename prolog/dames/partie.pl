% Charge le plateau et l'IA, qui fournit actuellement la generation des coups
% legaux. Le futur regles.pl pourra fournir cette liste de coups a verifier.
:- consult('plateau.pl').
:- consult('ia_aleatoire.pl').

% Lance une partie entre un joueur humain et une IA.
lancer_partie_joueur_ia(NiveauIA, PremierJoueur) :-
    avertir_niveau_non_aleatoire(NiveauIA),
    ( PremierJoueur == joueur ->
        ActeurBlanc = joueur,
        ActeurNoir = ia(NiveauIA, ia)
    ;
        ActeurBlanc = ia(NiveauIA, ia),
        ActeurNoir = joueur
    ),
    jouer_partie(ActeurBlanc, ActeurNoir, Gagnant),
    acteur_du_tour(Gagnant, ActeurBlanc, ActeurNoir, Vainqueur),
    afficher_gagnant(Vainqueur).

% Lance une partie entre deux IA, en affectant les couleurs selon le premier.
lancer_partie_ia_ia(NiveauIA1, NiveauIA2, PremierJoueur) :-
    avertir_niveau_non_aleatoire(NiveauIA1),
    avertir_niveau_non_aleatoire(NiveauIA2),
    ( PremierJoueur == ia1 ->
        ActeurBlanc = ia(NiveauIA1, ia1),
        ActeurNoir = ia(NiveauIA2, ia2)
    ;
        ActeurBlanc = ia(NiveauIA2, ia2),
        ActeurNoir = ia(NiveauIA1, ia1)
    ),
    jouer_partie(ActeurBlanc, ActeurNoir, Gagnant),
    acteur_du_tour(Gagnant, ActeurBlanc, ActeurNoir, Vainqueur),
    afficher_gagnant(Vainqueur).

% Simule NbParties, en alternant le premier joueur si Premier vaut alternance.
lancer_simulation(NbParties, NiveauIA1, NiveauIA2, Premier) :-
    avertir_niveau_non_aleatoire(NiveauIA1),
    avertir_niveau_non_aleatoire(NiveauIA2),
    simuler_parties(1, NbParties, NiveauIA1, NiveauIA2, Premier).

% Affiche un avertissement si le niveau choisi n'a pas encore d'algorithme.
avertir_niveau_non_aleatoire(random) :-
    !.
avertir_niveau_non_aleatoire(Niveau) :-
    write('Attention : le niveau '),
    write(Niveau),
    write(' n''est pas encore implemente ; l''IA jouera aleatoirement.'), nl.

% Initialise une partie et commence par les blancs.
jouer_partie(ActeurBlanc, ActeurNoir, Gagnant) :-
    plateau_initial(Plateau),
    nl,
    write('Debut de la partie.'), nl,
    tour_partie(Plateau, blanc, ActeurBlanc, ActeurNoir, Gagnant).

% Affiche le plateau, joue un coup et passe au joueur suivant.
% Si le joueur courant n'a aucun coup legal, son adversaire gagne.
tour_partie(Plateau, Joueur, ActeurBlanc, ActeurNoir, Gagnant) :-
    afficher_plateau(Plateau),
    coups_legaux(Plateau, Joueur, CoupsLegaux),
    ( CoupsLegaux = [] ->
        joueur_suivant(Joueur, Gagnant),
        afficher_fin_partie(Joueur)
    ;
        acteur_du_tour(Joueur, ActeurBlanc, ActeurNoir, Acteur),
        choisir_coup(Acteur, Plateau, Joueur, CoupsLegaux, Coup),
        appliquer_coup(Plateau, Joueur, Coup, NouveauPlateau),
        joueur_suivant(Joueur, JoueurSuivant),
        tour_partie(NouveauPlateau, JoueurSuivant,
                    ActeurBlanc, ActeurNoir, Gagnant)
    ).

% Associe la couleur du tour a l'acteur configure pour cette couleur.
acteur_du_tour(blanc, ActeurBlanc, _, ActeurBlanc).
acteur_du_tour(noir, _, ActeurNoir, ActeurNoir).

% Demande au joueur de choisir un coup legal, ou laisse l'IA choisir.
choisir_coup(joueur, _, _, CoupsLegaux, Coup) :-
    afficher_coups_legaux(CoupsLegaux, 1),
    lire_numero_coup(CoupsLegaux, Coup).
choisir_coup(ia(_, _), Plateau, Joueur, _, Coup) :-
    ia_aleatoire(Plateau, Coup, Joueur),
    write('Coup de l''IA : '),
    write(Coup), nl.

% Affiche les coups legaux avec un numero pour simplifier la saisie humaine.
afficher_coups_legaux([], _).
afficher_coups_legaux([Coup|Coups], Numero) :-
    write(Numero), write('. '), write(Coup), nl,
    NumeroSuivant is Numero + 1,
    afficher_coups_legaux(Coups, NumeroSuivant).

% Lit un numero de coup valide et recommence si la saisie est invalide.
lire_numero_coup(Coups, Coup) :-
    length(Coups, NombreCoups),
    repeat,
    write('Choisissez le numero du coup (avec un point) : '),
    read(Choix),
    ( integer(Choix),
      Choix >= 1,
      Choix =< NombreCoups,
      nth1(Choix, Coups, Coup) ->
        !
    ;
        write('Choix invalide. Veuillez recommencer.'), nl,
        fail
    ).

% Applique un coup legal et promeut un pion qui atteint la derniere rangee.
appliquer_coup(Plateau, Joueur, coup(Origine, Parcours, Prises),
               NouveauPlateau) :-
    case_a(Plateau, Origine, Piece),
    appliquer_parcours(Plateau, Origine, Piece, Parcours, Prises,
                       PlateauApresCoup, PositionFinale),
    ( promotion(Piece, Joueur, PositionFinale) ->
        dame_joueur(Joueur, Dame),
        remplacer_case(PlateauApresCoup, PositionFinale, Dame, NouveauPlateau)
    ;
        NouveauPlateau = PlateauApresCoup
    ).

% Termine l'application d'un parcours lorsque toutes ses etapes sont traitees.
appliquer_parcours(Plateau, Position, _, [], [], Plateau, Position).

% Applique un deplacement simple (un seul point d'arrivee, aucune prise).
appliquer_parcours(Plateau, Origine, Piece, [Destination], [],
                   NouveauPlateau, Destination) :-
    remplacer_case(Plateau, Origine, case_vide, PlateauVide),
    remplacer_case(PlateauVide, Destination, Piece, NouveauPlateau).

% Applique une etape de prise, puis continue le parcours de rafle.
appliquer_parcours(Plateau, Position, Piece, [Destination|Destinations],
                   [Prise|Prises], NouveauPlateau, PositionFinale) :-
    appliquer_prise(Plateau, Position, Destination, Prise, Piece, PlateauSuivant),
    appliquer_parcours(PlateauSuivant, Destination, Piece, Destinations,
                       Prises, NouveauPlateau, PositionFinale).

% Passe du joueur blanc au joueur noir, ou inversement.
joueur_suivant(blanc, noir).
joueur_suivant(noir, blanc).

% Indique quel joueur n'a plus de coup legal.
afficher_fin_partie(JoueurSansCoup) :-
    write('Le joueur '), write(JoueurSansCoup),
    write(' n''a plus de coup legal.'), nl.

% Affiche le nom et le niveau de l'IA victorieuse.
afficher_gagnant(ia(Niveau, NomIA)) :-
    write('Partie terminee. Vainqueur : '),
    write(NomIA), write(' (niveau '), write(Niveau), write(').'), nl.

% Signale une victoire du joueur humain.
afficher_gagnant(joueur) :-
    write('Partie terminee. Vainqueur : '),
    write('joueur humain.'), nl.

% Affiche la couleur gagnante si aucun acteur n'est associe a celle-ci.
afficher_gagnant(Joueur) :-
    write('Partie terminee. Vainqueur : '),
    write(Joueur), write('.'), nl.

% Simule les parties une par une et affiche le numero de chaque partie.
simuler_parties(Numero, Nombre, _, _, _) :-
    Numero > Nombre,
    !.
simuler_parties(Numero, Nombre, NiveauIA1, NiveauIA2, Premier) :-
    premier_de_la_partie(Premier, Numero, PremierPartie),
    nl,
    write('=== Partie '), write(Numero), write(' ==='), nl,
    simuler_une_partie(NiveauIA1, NiveauIA2, PremierPartie),
    NumeroSuivante is Numero + 1,
    simuler_parties(NumeroSuivante, Nombre, NiveauIA1, NiveauIA2, Premier).

% Joue une partie d'IA contre IA et affiche l'identite de la gagnante.
simuler_une_partie(NiveauIA1, NiveauIA2, PremierJoueur) :-
    ( PremierJoueur == ia1 ->
        ActeurBlanc = ia(NiveauIA1, ia1),
        ActeurNoir = ia(NiveauIA2, ia2)
    ;
        ActeurBlanc = ia(NiveauIA2, ia2),
        ActeurNoir = ia(NiveauIA1, ia1)
    ),
    jouer_partie(ActeurBlanc, ActeurNoir, Gagnant),
    acteur_du_tour(Gagnant, ActeurBlanc, ActeurNoir, Vainqueur),
    afficher_gagnant(Vainqueur).

% Determine quelle IA commence pour la partie Numero.
premier_de_la_partie(ia1, _, ia1).
premier_de_la_partie(ia2, _, ia2).
premier_de_la_partie(alternance, Numero, ia1) :-
    1 is Numero mod 2.
premier_de_la_partie(alternance, Numero, ia2) :-
    0 is Numero mod 2.
