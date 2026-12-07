# ALIA

## Jouer au morpion

Depuis le dossier du projet, lancer :

```sh
swipl -q -s main.pl
```

Le menu propose une partie humain contre IA ou IA contre IA. La profondeur de
recherche est reglable de 1 a 9 ; 5 est conseille, car l'IA ne fait pas encore
d'elagage et les profondeurs elevees peuvent etre lentes.

## Lancer les tests

```sh
swipl -q -s test/morpion/test_morpion.pl -g run_tests -t halt
swipl -q -s test/dames/tests_heuristique.pl -g run_tests -t halt
swipl -q -s test/dames/tests_ia_aleatoire.pl -g run_tests -t halt
swipl -q -s test/dames/tests_plateau.pl -g run_tests -t halt
swipl -q -s test/dames/tests_regles.pl -g run_tests -t halt
```