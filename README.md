# ALIA

## Jouer aux dames

Depuis la racine du projet, lancer le menu dans PowerShell :

```sh
swipl -q -s .\prolog\dames\menu.pl -g menu -t halt
```

Le menu propose trois modes : Joueur contre IA, IA contre IA et simulation de
plusieurs parties.

### Regles du jeu

- Le plateau comporte 10 x 10 cases et chaque joueur commence avec 20 pions.
  Seules les cases foncees sont jouables.
- Les blancs commencent.
- Un pion avance d'une case en diagonale vers l'avant. Pour capturer, il saute
  par-dessus un pion adverse et peut le faire vers l'avant ou vers l'arriere.
- Une dame se deplace en diagonale sur plusieurs cases libres. Elle peut
  capturer une piece adverse a distance et atterrir sur une case libre situee
  derriere celle-ci.
- La prise est obligatoire. Si plusieurs prises sont possibles, il faut choisir
  un chemin qui capture le plus grand nombre de pieces.
- Une prise multiple se poursuit tant qu'une nouvelle capture est possible.
- Un pion qui atteint la derniere rangee devient une dame a la fin de son coup.
- Un joueur qui ne peut plus jouer perd.
- La partie est nulle apres 25 coups de chaque joueur sans deplacement de pion
  ni prise (seuls des deplacements de dames ont alors ete joues).

### Niveaux de l'IA

- **Random** : choisit aleatoirement parmi les coups legaux.
- **Facile** : recherche a profondeur 1.
- **Moyenne** : recherche a profondeur 2.
- **Difficile** : recherche a profondeur 5.

Les niveaux Facile, Moyenne et Difficile utilisent NegaMax avec elagage
Alpha-Beta. Une profondeur plus elevee peut augmenter le temps de calcul.

## Lancer les tests

```sh
swipl -q -s test/morpion/test_morpion.pl -g run_tests -t halt
swipl -q -s test/dames/tests_heuristique.pl -g run_tests -t halt
swipl -q -s test/dames/tests_ia_aleatoire.pl -g run_tests -t halt
swipl -q -s test/dames/tests_plateau.pl -g run_tests -t halt
swipl -q -s test/dames/tests_regles.pl -g run_tests -t halt
swipl -q -s test/dames/tests_partie.pl -g run_tests -t halt
```