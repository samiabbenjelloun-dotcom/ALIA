% Charge les regles partagees par le moteur de partie et l'IA.
:- consult('regles.pl').
:- consult('../../ia/dames/ia_aleatoire.pl').
:- consult('../../ia/dames/ia.pl').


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
    jouer_partie(ActeurBlanc, ActeurNoir, Resultat),
    afficher_resultat(Resultat, ActeurBlanc, ActeurNoir).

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
    jouer_partie(ActeurBlanc, ActeurNoir, Resultat),
    afficher_resultat(Resultat, ActeurBlanc, ActeurNoir).

% Simule NbParties, en alternant le premier joueur si Premier vaut alternance.
lancer_simulation(NbParties, NiveauIA1, NiveauIA2, Premier) :-
    avertir_niveau_non_aleatoire(NiveauIA1),
    avertir_niveau_non_aleatoire(NiveauIA2),
    simuler_parties(1, NbParties, NiveauIA1, NiveauIA2, Premier,
                    0, 0, 0, VictoiresIA1, VictoiresIA2, MatchsNuls),
    afficher_bilan_simulation(NbParties, NiveauIA1, NiveauIA2,
                              VictoiresIA1, VictoiresIA2, MatchsNuls).

% Affiche un avertissement si le niveau choisi n'a pas encore d'algorithme.
avertir_niveau_non_aleatoire(random) :-
    !.
avertir_niveau_non_aleatoire(Niveau) :-
    profondeur_niveau(Niveau, _),
    !.
avertir_niveau_non_aleatoire(Niveau) :-
    write('Attention : le niveau '),
    write(Niveau),
    write(' n''est pas encore implemente ; l''IA jouera aleatoirement.'), nl.


% Initialise une partie et commence par les blancs.
jouer_partie(ActeurBlanc, ActeurNoir, Resultat) :-
    plateau_initial(Plateau),
    nl,
    write('Debut de la partie.'), nl,
    % L'historique est vide au debut et sera transmis de tour en tour.
    tour_partie(Plateau, blanc, ActeurBlanc, ActeurNoir, [], afficher, Resultat).

% Verifie la fin avant de demander un coup. Si la partie continue, le coup
% applique est ajoute a l'historique avant de passer au joueur suivant.
tour_partie(Plateau, Joueur, ActeurBlanc, ActeurNoir,
            Historique, ModeAffichage, Resultat) :-
    afficher_plateau_si_demande(ModeAffichage, Plateau),
    coups_legaux(Plateau, Joueur, CoupsLegaux),
    resultat_fin_partie(Joueur, CoupsLegaux, Historique, EtatPartie),
    ( EtatPartie == continuer ->
        acteur_du_tour(Joueur, ActeurBlanc, ActeurNoir, Acteur),
        choisir_coup(Acteur, Plateau, Joueur, CoupsLegaux,
                     ModeAffichage, Coup),
        appliquer_coup(Plateau, Coup, NouveauPlateau),
        enregistrer_coup(Plateau, Coup, NouveauPlateau, Joueur,
                         Historique, NouvelHistorique),
        joueur_suivant(Joueur, JoueurSuivant),
        tour_partie(NouveauPlateau, JoueurSuivant,
                    ActeurBlanc, ActeurNoir, NouvelHistorique,
                    ModeAffichage, Resultat)
    ;
        % Resultat n'est lie qu'a la fin; "continuer" reste un etat intermediaire.
        Resultat = EtatPartie,
        afficher_fin_partie_si_demande(ModeAffichage, Resultat, Joueur)
    ).

% Affiche le plateau uniquement pour une partie interactive.
afficher_plateau_si_demande(afficher, Plateau) :-
    afficher_plateau(Plateau).
afficher_plateau_si_demande(silencieux, _) :-
    !.

% Renvoie victoire(Couleur) si le joueur est bloque, match_nul(Raison) si
% le seuil sans progression est atteint, ou continuer si la partie se poursuit.
resultat_fin_partie(Joueur, CoupsLegaux, Historique, Resultat) :-
    (   CoupsLegaux == []
    ->  joueur_suivant(Joueur, Gagnant),
        Resultat = victoire(Gagnant)
    ;   vingt_cinq_tours_sans_progression(Historique)
    ->  Resultat = match_nul(sans_progression)
    ;   Resultat = continuer
    ).

% Chaque tour de jeu ajoute un demi-coup a l'historique. La regle de 25 tours
% par joueur exige donc 50 demi-coups consecutifs sans progression.
vingt_cinq_tours_sans_progression(Historique) :-
    length(CinquanteDerniersCoups, 50),
    append(CinquanteDerniersCoups, _, Historique),
    maplist(coup_sans_progression, CinquanteDerniersCoups),
    % L'alternance des tours garantit normalement la repartition; on la verifie.
    findall(Joueur,
            member(coup_joue(Joueur, _, dame_sans_prise), CinquanteDerniersCoups),
            Joueurs),
    include(==(blanc), Joueurs, ToursBlancs),
    include(==(noir), Joueurs, ToursNoirs),
    length(ToursBlancs, 25),
    length(ToursNoirs, 25).

% Seuls les deplacements de dames sans prise comptent dans la serie.
coup_sans_progression(coup_joue(_, _, dame_sans_prise)).

% Ajoute le coup en tete de l'historique, du plus recent au plus ancien.
% Un coup de pion ou une prise est marque pour interrompre la serie de dames.
enregistrer_coup(Plateau, Coup, NouveauPlateau, Joueur,
                 Historique, [coup_joue(Joueur, Coup, Type)|Historique]) :-
    Coup = coup(position(Ligne, Colonne), _),
    case_plateau(Plateau, position(Ligne, Colonne), Piece),
    (   pion(Piece)
    ->  Type = pion_bouge
    ;   nombre_pieces(Plateau, Avant),
        nombre_pieces(NouveauPlateau, Apres),
        (   Avant =:= Apres
        ->  Type = dame_sans_prise
        ;   Type = prise
        )
    ).

% Compte toutes les pieces avant ou apres un coup. Une baisse indique une prise,
% y compris lorsqu'une dame capture sur une seule etape de parcours.
nombre_pieces(Plateau, Nombre) :-
    findall(Piece,
            ( member(Piece, Plateau),
              memberchk(Piece, [pion_blanc, pion_noir,
                                dame_blanche, dame_noire])
            ),
            Pieces),
    length(Pieces, Nombre).

% Associe la couleur du tour a l'acteur configure pour cette couleur.
acteur_du_tour(blanc, ActeurBlanc, _, ActeurBlanc).
acteur_du_tour(noir, _, ActeurNoir, ActeurNoir).

% Profondeur de recherche associee a chaque niveau d'IA.
profondeur_niveau(facile, 1).
profondeur_niveau(moyenne, 2).
profondeur_niveau(difficile, 3).

% IA NegaMax, partie interactive : choisit et affiche le coup.
choisir_coup(ia(Niveau, _), Plateau, Joueur, _, afficher, Coup) :-
    profondeur_niveau(Niveau, Prof),
    !,
    meilleur_coup(Plateau, Joueur, Prof, Coup, _),
    write('Coup de l''IA : '),
    write(Coup), nl.
% IA NegaMax, simulation : choisit sans afficher.
choisir_coup(ia(Niveau, _), Plateau, Joueur, _, silencieux, Coup) :-
    profondeur_niveau(Niveau, Prof),
    !,
    meilleur_coup(Plateau, Joueur, Prof, Coup, _).

% Demande au joueur de choisir un coup legal pendant une partie interactive.
choisir_coup(joueur, _, _, CoupsLegaux, afficher, Coup) :-
    afficher_coups_legaux(CoupsLegaux, 1),
    lire_numero_coup(CoupsLegaux, Coup).
% Laisse l'IA choisir un coup et l'affiche pendant une partie interactive.
choisir_coup(ia(_, _), _, _, CoupsLegaux, afficher, Coup) :-
    ia_aleatoire(CoupsLegaux, Coup),
    write('Coup de l''IA : '),
    write(Coup), nl.
% Choisit le coup de l'IA sans affichage pendant une simulation.
choisir_coup(ia(_, _), _, _, CoupsLegaux, silencieux, Coup) :-
    ia_aleatoire(CoupsLegaux, Coup).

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

% Passe du joueur blanc au joueur noir, ou inversement.
joueur_suivant(blanc, noir).
joueur_suivant(noir, blanc).

% Affiche la cause de la fin; un match nul n'attribue ni gagnant ni perdant.
afficher_fin_partie_si_demande(afficher, victoire(_), JoueurSansCoup) :-
    write('Le joueur '), write(JoueurSansCoup),
    write(' n''a plus de coup legal.'), nl.
afficher_fin_partie_si_demande(afficher, match_nul(sans_progression), _) :-
    write('Match nul : 25 tours de chaque joueur sans mouvement de pion ni prise.'), nl.
afficher_fin_partie_si_demande(silencieux, _, _) :-
    !.

afficher_resultat(victoire(Couleur), ActeurBlanc, ActeurNoir) :-
    acteur_du_tour(Couleur, ActeurBlanc, ActeurNoir, Vainqueur),
    afficher_gagnant(Vainqueur).
afficher_resultat(match_nul(_), _, _) :-
    write('Partie terminee sur un match nul.'), nl.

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

% Simule toutes les parties sans afficher leur deroulement et compte les resultats.
simuler_parties(Numero, Nombre, _, _, _, VictoiresIA1, VictoiresIA2, MatchsNuls,
                VictoiresIA1, VictoiresIA2, MatchsNuls) :-
    Numero > Nombre,
    !.
simuler_parties(Numero, Nombre, NiveauIA1, NiveauIA2, Premier,
                IA1Avant, IA2Avant, NulsAvant,
                VictoiresIA1, VictoiresIA2, MatchsNuls) :-
    premier_de_la_partie(Premier, Numero, PremierPartie),
    simuler_une_partie(NiveauIA1, NiveauIA2, PremierPartie, Resultat),
    compter_resultat(Resultat, IA1Avant, IA2Avant, NulsAvant,
                     IA1Apres, IA2Apres, NulsApres),
    NumeroSuivante is Numero + 1,
    simuler_parties(NumeroSuivante, Nombre, NiveauIA1, NiveauIA2, Premier,
                    IA1Apres, IA2Apres, NulsApres,
                    VictoiresIA1, VictoiresIA2, MatchsNuls).

% Joue une partie d'IA contre IA sans afficher son deroulement.
simuler_une_partie(NiveauIA1, NiveauIA2, PremierJoueur, Resultat) :-
    ( PremierJoueur == ia1 ->
        ActeurBlanc = ia(NiveauIA1, ia1),
        ActeurNoir = ia(NiveauIA2, ia2)
    ;
        ActeurBlanc = ia(NiveauIA2, ia2),
        ActeurNoir = ia(NiveauIA1, ia1)
    ),
    plateau_initial(Plateau),
    tour_partie(Plateau, blanc, ActeurBlanc, ActeurNoir, [],
                silencieux, ResultatCouleur),
    resultat_ia(ResultatCouleur, ActeurBlanc, ActeurNoir, Resultat).

% Convertit la couleur gagnante en identite IA, qui varie avec le premier tour.
resultat_ia(victoire(Couleur), ActeurBlanc, ActeurNoir, victoire(NomIA)) :-
    acteur_du_tour(Couleur, ActeurBlanc, ActeurNoir, ia(_, NomIA)).
resultat_ia(match_nul(Raison), _, _, match_nul(Raison)).

% Incremente le compteur correspondant au resultat d'une partie.
compter_resultat(victoire(ia1), IA1Avant, IA2Avant, Nuls,
                 IA1Apres, IA2Apres, Nuls) :-
    incrementer_compteur(ia1, IA1Avant, IA2Avant, IA1Apres, IA2Apres).
compter_resultat(victoire(ia2), IA1Avant, IA2Avant, Nuls,
                 IA1Apres, IA2Apres, Nuls) :-
    incrementer_compteur(ia2, IA1Avant, IA2Avant, IA1Apres, IA2Apres).
compter_resultat(match_nul(_), IA1, IA2, NulsAvant,
                 IA1, IA2, NulsApres) :-
    NulsApres is NulsAvant + 1.

% Ajoute une victoire au compteur de l'IA indiquee.
incrementer_compteur(ia1, IA1Avant, IA2, IA1Apres, IA2) :-
    IA1Apres is IA1Avant + 1.
incrementer_compteur(ia2, IA1, IA2Avant, IA1, IA2Apres) :-
    IA2Apres is IA2Avant + 1.

% Affiche le tableau recapitulatif des resultats de la simulation.
afficher_bilan_simulation(Nombre, NiveauIA1, NiveauIA2,
                          VictoiresIA1, VictoiresIA2, MatchsNuls) :-
    nl,
    write('=== Bilan des parties simulees ==='), nl,
    write('Nombre de parties : '), write(Nombre), nl,
    write('Resultat | Nombre'), nl,
    write('IA 1 ('), write(NiveauIA1), write(') | '),
    write(VictoiresIA1), nl,
    write('IA 2 ('), write(NiveauIA2), write(') | '),
    write(VictoiresIA2), nl,
    write('Matchs nuls | '), write(MatchsNuls), nl.

% Determine quelle IA commence pour la partie Numero.
premier_de_la_partie(ia1, _, ia1).
premier_de_la_partie(ia2, _, ia2).
premier_de_la_partie(alternance, Numero, ia1) :-
    1 is Numero mod 2.
premier_de_la_partie(alternance, Numero, ia2) :-
    0 is Numero mod 2.