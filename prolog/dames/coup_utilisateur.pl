:- consult(regles).

% Le coup retourne est un element de la liste des coups legaux.
coup_utilisateur(Plateau, Couleur, Coup) :-
% demande à regles.pl la liste des coups autorisés dans cette position.
    coups_legaux(Plateau, Couleur, CoupsLegaux),
    ( CoupsLegaux == [] ->
        write('Aucun coup legal pour ce joueur.'),
        nl,
        fail
    ;
        write('Coups legaux : '),
        % affiche les choix possibles
        writeln(CoupsLegaux),
        saisir_coup(CoupsLegaux, Coup)
    ).

% demande au joueur d’en saisir un.
saisir_coup(CoupsLegaux, Coup) :-
    write('Saisir un coup, puis terminer par un point.'),
    nl,
    write('Format : coup(position(Ligne,Colonne), [position(Ligne,Colonne), ...]).'),
    nl,
    % read(Coup) lit un terme Prolog. Il faut donc terminer la saisie par un point.
    read(Coup),
    ( Coup == end_of_file ->
        write('Fin de la saisie.'),
        nl,
        fail
    ; coup_identique(Coup, CoupsLegaux) ->
        true
    ;
        write('Ce coup n''est pas legal. Recommencez.'),
        nl,
        saisir_coup(CoupsLegaux, Coup)
    ).
