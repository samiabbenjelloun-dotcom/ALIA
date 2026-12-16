# ALIA

## Jouer aux dames

Depuis la racine du projet, lancez le menu avec SWI-Prolog :

```sh
swipl -q -s .\prolog\dames\menu.pl -g menu -t halt
```

Le menu propose trois modes : joueur contre IA, IA contre IA et simulation de
plusieurs parties.

### Règles du jeu

- Le plateau comporte 10 x 10 cases. Chaque joueur commence avec 20 pions.
  Seules les cases foncées sont jouables.
- Les blancs commencent.
- Un pion avance d'une case en diagonale. Il peut capturer vers l'avant ou
  vers l'arrière en sautant par-dessus un pion adverse.
- Une dame se déplace en diagonale sur plusieurs cases libres et peut capturer
  une pièce adverse à distance.
- Les prises sont obligatoires. Lorsqu'il existe plusieurs prises, il faut
  choisir un chemin qui capture le plus de pièces.
- Une prise multiple continue tant qu'une autre capture est possible.
- Un pion qui atteint la dernière rangée devient une dame à la fin de son coup.
- Un joueur qui ne peut plus jouer perd.
- La partie est nulle après 25 tours de chaque joueur sans mouvement de pion
  ni prise.

### Niveaux de l'IA

- **Random** : choisit un coup légal au hasard.
- **Facile** : recherche à la profondeur 1.
- **Moyenne** : recherche à la profondeur 2.
- **Difficile** : recherche à la profondeur 5.

Les trois derniers niveaux utilisent NegaMax avec élagage Alpha-Beta. Une
profondeur plus élevée peut augmenter le temps de calcul.
