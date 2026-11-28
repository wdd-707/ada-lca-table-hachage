#!/bin/bash
# Mesurer le temps utilisateur (user) de evaluer_alea_lca et evaluer_alea_th
# pour Borne = 10, 100, 1000, 10000, 100000 et Taille = 10 ... 10^7.
#
# Usage : ./mesurer.sh [limite_en_secondes]
# Chaque exécution est interrompue au-delà de la limite (120 s de temps réel
# par défaut) : elle est alors notée "> limite".
#
# Prérequis : avoir compilé le projet (gprbuild -P pr02.gpr).

LIMITE=${1:-120}
TIMEFORMAT='%U'   # le mot-clé time de bash n'affiche que le temps utilisateur

mesurer() {
    # $1 = programme, $2 = borne, $3 = taille
    local temps
    temps=$( { time timeout "$LIMITE" "./$1" "$2" "$3" > /dev/null 2>&1; } 2>&1 )
    if [ $? -eq 0 ]; then
        printf "%s" "$temps"
    else
        printf "> %s" "$LIMITE"
    fi
}

printf "%-8s %-10s %-12s %-12s\n" "Borne" "Taille" "LCA (s)" "TH (s)"
for borne in 10 100 1000 10000 100000; do
    for taille in 10 100 1000 10000 100000 1000000 10000000; do
        lca=$(mesurer evaluer_alea_lca "$borne" "$taille")
        th=$(mesurer evaluer_alea_th "$borne" "$taille")
        printf "%-8s %-10s %-12s %-12s\n" "$borne" "$taille" "$lca" "$th"
    done
done
