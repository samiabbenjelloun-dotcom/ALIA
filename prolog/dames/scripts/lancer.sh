#!/bin/sh
# lancer.sh -- Lance une partie de dames sans passer par le menu.
#
# Usage (depuis prolog/dames, ou avec le chemin complet depuis n'importe ou) :
#   scripts/lancer.sh ia   NIVEAU1 NIVEAU2      une partie IA contre IA, affichée coup par coup
#   scripts/lancer.sh sim  NB NIVEAU1 NIVEAU2   NB parties IA contre IA, sans affichage, avec bilan
#   scripts/lancer.sh joueur NIVEAU             une partie Joueur (blancs) contre IA (noirs)
#
# NIVEAU : random | facile | moyenne | difficile
#
# Exemples :
#   scripts/lancer.sh ia difficile random
#   scripts/lancer.sh sim 20 moyenne facile
#   scripts/lancer.sh joueur difficile

# Le script est dans prolog/dames/scripts/ ; le jeu est dans prolog/dames/.
# On se place dans le dossier du jeu : partie.pl charge regles.pl, ia.pl...
# avec des chemins relatifs.
cd "$(dirname "$0")/.." || exit 1

niveau_valide() {
    case "$1" in
        random|facile|moyenne|difficile) return 0 ;;
        *) echo "Niveau inconnu : '$1' (random | facile | moyenne | difficile)" >&2
           return 1 ;;
    esac
}

usage() {
    sed -n '3,9p' "$0" | sed 's/^# \{0,1\}//'
    exit 1
}

case "$1" in
    ia)
        [ $# -eq 3 ] || usage
        niveau_valide "$2" && niveau_valide "$3" || exit 1
        # ia1 (NIVEAU1) joue les blancs et commence.
        swipl -q -g "lancer_partie_ia_ia($2, $3, ia1)" -t halt partie.pl
        ;;
    sim)
        [ $# -eq 4 ] || usage
        case "$2" in
            ''|*[!0-9]*) echo "NB doit etre un entier positif." >&2; exit 1 ;;
        esac
        niveau_valide "$3" && niveau_valide "$4" || exit 1
        # alternance : chaque IA commence une partie sur deux.
        swipl -q -g "lancer_simulation($2, $3, $4, alternance)" -t halt partie.pl
        ;;
    joueur)
        [ $# -eq 2 ] || usage
        niveau_valide "$2" || exit 1
        # Le joueur humain joue les blancs et commence.
        swipl -q -g "lancer_partie_joueur_ia($2, joueur)" -t halt partie.pl
        ;;
    *)
        usage
        ;;
esac