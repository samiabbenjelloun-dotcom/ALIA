% Charge les règles utilisées par la partie et les IA.
:- consult('regles.pl').
:- consult('../../ia/dames/ia_aleatoire.pl').
:- consult('../../ia/dames/ia.pl').
:- consult('coup_utilisateur.pl').


% Lance une partie entre un joueur et une IA.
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

% Lance une partie entre deux IA. PremierJoueur indique celle qui commence.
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

% Lance plusieurs parties et affiche le bilan des résultats.
lancer_simulation(NbParties, NiveauIA1, NiveauIA2, Premier) :-
    avertir_niveau_non_aleatoire(NiveauIA1),
    avertir_niveau_non_aleatoire(NiveauIA2),
    simuler_parties(1, NbParties, NiveauIA1, NiveauIA2, Premier,0, 0, 0, VictoiresIA1, VictoiresIA2, MatchsNuls),
    afficher_bilan_simulation(NbParties, NiveauIA1, NiveauIA2,VictoiresIA1, VictoiresIA2, MatchsNuls).

% Prévient si le niveau choisi n'est pas encore disponible.
avertir_niveau_non_aleatoire(random) :- !.
avertir_niveau_non_aleatoire(Niveau) :-
    profondeur_niveau(Niveau, _),
    !.
avertir_niveau_non_aleatoire(Niveau) :-
    write('Attention : le niveau '),
    write(Niveau),
    write(' n''est pas encore implemente ; l''IA jouera aleatoirement.'), nl.


% Initialise une partie. Les blancs commencent.
jouer_partie(ActeurBlanc, ActeurNoir, Resultat) :-
    plateau_initial(Plateau),
    nl,
    write('Debut de la partie.'), nl,
    % L'historique des coups commence vide.
    tour_partie(Plateau, blanc, ActeurBlanc, ActeurNoir, [], afficher, Resultat).

% Vérifie si la partie est terminée, puis joue un coup et passe au joueur suivant.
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
        % Le résultat final est fixé quand la partie se termine.
        Resultat = EtatPartie,
        afficher_fin_partie_si_demande(ModeAffichage, Resultat, Joueur)
    ).

% Affiche le plateau pendant une partie interactive.
afficher_plateau_si_demande(afficher, Plateau) :-
    afficher_plateau(Plateau).
afficher_plateau_si_demande(silencieux, _) :-
    !.

% Détermine si la partie continue, se termine par une victoire ou un match nul.
resultat_fin_partie(Joueur, CoupsLegaux, Historique, Resultat) :-
    (   CoupsLegaux == []
    ->  joueur_suivant(Joueur, Gagnant),
        Resultat = victoire(Gagnant)
    ;   vingt_cinq_tours_sans_progression(Historique)
    ->  Resultat = match_nul(sans_progression)
    ;   Resultat = continuer
    ).

% Vérifie si chaque joueur a effectué 25 tours sans mouvement de pion ni prise.
vingt_cinq_tours_sans_progression(Historique) :-
    length(CinquanteDerniersCoups, 50),
    append(CinquanteDerniersCoups, _, Historique),
    maplist(coup_sans_progression, CinquanteDerniersCoups),
    % Vérifie que les 50 coups comprennent 25 tours de chaque joueur.
    findall(Joueur,
            member(coup_joue(Joueur, _, dame_sans_prise), CinquanteDerniersCoups),
            Joueurs),
    include(==(blanc), Joueurs, ToursBlancs),
    include(==(noir), Joueurs, ToursNoirs),
    length(ToursBlancs, 25),
    length(ToursNoirs, 25).

% Seuls les déplacements de dames sans prise comptent dans cette série.
coup_sans_progression(coup_joue(_, _, dame_sans_prise)).

% Ajoute le coup à l'historique et indique s'il fait progresser la partie.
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

% Compte les pièces pour détecter une prise.
nombre_pieces(Plateau, Nombre) :-
    findall(Piece,
            ( member(Piece, Plateau),
              memberchk(Piece, [pion_blanc, pion_noir,
                                dame_blanche, dame_noire])
            ),
            Pieces),
    length(Pieces, Nombre).

% Trouve l'acteur associé à la couleur qui joue.
acteur_du_tour(blanc, ActeurBlanc, _, ActeurBlanc).
acteur_du_tour(noir, _, ActeurNoir, ActeurNoir).

% Profondeur de recherche de chaque niveau de l'IA.
profondeur_niveau(facile, 1).
profondeur_niveau(moyenne, 2).
profondeur_niveau(difficile, 5).

% Choisit et affiche le coup de l'IA pendant une partie.
choisir_coup(ia(Niveau, NomIA), Plateau, Joueur, _, afficher, Coup) :-
    profondeur_niveau(Niveau, Prof),
    !,
    meilleur_coup(Plateau, Joueur, Prof, Coup, _),
    afficher_identite_ia(NomIA, Niveau),
    write(' joue : '),
    afficher_coup_texte(Coup), nl.
% Choisit le coup de l'IA sans l'afficher pendant une simulation.
choisir_coup(ia(Niveau, _), Plateau, Joueur, _, silencieux, Coup) :-
    profondeur_niveau(Niveau, Prof),
    !,
    meilleur_coup(Plateau, Joueur, Prof, Coup, _).

% Demande au joueur de choisir un coup légal.
choisir_coup(joueur, Plateau, Couleur, _, afficher, Coup) :-
    coup_utilisateur(Plateau, Couleur, Coup).
% L'IA choisit un coup au hasard et l'affiche.
choisir_coup(ia(Niveau, NomIA), _, _, CoupsLegaux, afficher, Coup) :-
    ia_aleatoire(CoupsLegaux, Coup),
    afficher_identite_ia(NomIA, Niveau),
    write(' joue aleatoirement : '),
    afficher_coup_texte(Coup), nl.
% L'IA choisit un coup au hasard sans l'afficher.
choisir_coup(ia(_, _), _, _, CoupsLegaux, silencieux, Coup) :-
    ia_aleatoire(CoupsLegaux, Coup).

% Affiche le nom et le niveau de l'IA.
afficher_identite_ia(NomIA, Niveau) :-
    write(NomIA),
    write(' (niveau '),
    write(Niveau),
    write(')').

% Passe au joueur suivant.
joueur_suivant(blanc, noir).
joueur_suivant(noir, blanc).

% Affiche la raison de la fin de partie.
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

% Affiche le nom et le niveau de l'IA gagnante.
afficher_gagnant(ia(Niveau, NomIA)) :-
    write('Partie terminee. Vainqueur : '),
    write(NomIA), write(' (niveau '), write(Niveau), write(').'), nl.

% Affiche la victoire du joueur.
afficher_gagnant(joueur) :-
    write('Partie terminee. Vainqueur : '),
    write('joueur humain.'), nl.

% Affiche le gagnant si aucun acteur connu ne lui est associé.
afficher_gagnant(Joueur) :-
    write('Partie terminee. Vainqueur : '),
    write(Joueur), write('.'), nl.

% Simule les parties et compte les victoires et les matchs nuls.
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

% Joue une partie entre deux IA sans afficher les coups.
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

% Trouve quelle IA a gagné.
resultat_ia(victoire(Couleur), ActeurBlanc, ActeurNoir, victoire(NomIA)) :-
    acteur_du_tour(Couleur, ActeurBlanc, ActeurNoir, ia(_, NomIA)).
resultat_ia(match_nul(Raison), _, _, match_nul(Raison)).

% Met à jour le compteur selon le résultat.
compter_resultat(victoire(ia1), IA1Avant, IA2Avant, Nuls,
                 IA1Apres, IA2Apres, Nuls) :-
    incrementer_compteur(ia1, IA1Avant, IA2Avant, IA1Apres, IA2Apres).
compter_resultat(victoire(ia2), IA1Avant, IA2Avant, Nuls,
                 IA1Apres, IA2Apres, Nuls) :-
    incrementer_compteur(ia2, IA1Avant, IA2Avant, IA1Apres, IA2Apres).
compter_resultat(match_nul(_), IA1, IA2, NulsAvant,
                 IA1, IA2, NulsApres) :-
    NulsApres is NulsAvant + 1.

% Ajoute une victoire au compteur de l'IA gagnante.
incrementer_compteur(ia1, IA1Avant, IA2, IA1Apres, IA2) :-
    IA1Apres is IA1Avant + 1.
incrementer_compteur(ia2, IA1, IA2Avant, IA1, IA2Apres) :-
    IA2Apres is IA2Avant + 1.

% Affiche le bilan des parties simulées.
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

% Détermine quelle IA commence la partie.
premier_de_la_partie(ia1, _, ia1).
premier_de_la_partie(ia2, _, ia2).
premier_de_la_partie(alternance, Numero, ia1) :-
    1 is Numero mod 2.
premier_de_la_partie(alternance, Numero, ia2) :-
    0 is Numero mod 2.