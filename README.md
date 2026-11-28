# Structures de données associatives en Ada : LCA et table de hachage

Mini-projet de programmation impérative (N7, 1re année SN) : deux
implantations **génériques** d'une structure de données associative (SDA,
l'équivalent d'un `dict` Python), puis leur comparaison expérimentale.

- **LCA** : liste chaînée associative (versions itérative et récursive
  d'`Enregistrer` et `Supprimer`).
- **TH** : table de hachage dont chaque case est une LCA (gestion des
  collisions par chaînage), paramétrée par sa capacité et sa fonction de
  hachage.
- **evaluer_alea** : mesure de la qualité d'un générateur aléatoire, qui
  sert de banc d'essai pour comparer LCA et TH.

## Opérations d'une SDA

`Initialiser`, `Est_Vide`, `Detruire`, `Enregistrer`, `La_Valeur`,
`Cle_Presente`, `Taille`, `Supprimer`, `Faire_Pour_Chaque` (continue même
si le traitement échoue sur un couple) et `Afficher_Debug`.
Les contrats (pré/postconditions) sont vérifiés à l'exécution avec `-gnata`,
et une clé absente lève `Cle_Absente_Error`.

## Organisation

| Fichier | Rôle |
|---|---|
| `lca.ads`, `lca.adb` | Module générique LCA |
| `th.ads`, `th.adb` | Module générique TH (construit sur LCA) |
| `sda_exceptions.ads` | Exception `Cle_Absente_Error` |
| `scenario_lca.adb`, `scenario_th.adb` | Scénarios d'utilisation avec `pragma Assert` |
| `tester_lca.adb`, `tester_th.adb` | Programmes de test |
| `sujet_lca.adb`, `sujet_th.adb` | Exemples d'affichage demandés par le sujet |
| `evaluer_alea_lca.adb`, `evaluer_alea_th.adb` | Comparaison LCA / TH |
| `alea.ads`, `alea.adb`, `exemple_*.adb` | Fichiers fournis (générateur aléatoire, exemples) |
| `mesurer.sh` | Mesure des temps d'exécution LCA / TH |
| `LISEZ-MOI.txt`, `questions.txt` | Compte-rendu et réponses aux questions |

## Compiler et exécuter

Prérequis : GNAT (par exemple `sudo apt install gnat gprbuild` sous Ubuntu).

```sh
gprbuild -P pr02.gpr          # compile tous les programmes

./tester_lca                  # tests du module LCA
./tester_th                   # tests du module TH
./sujet_th                    # affichage de la table du sujet

./evaluer_alea_th 1000 10000000
./evaluer_alea_lca 1000 100000

valgrind --leak-check=full ./scenario_lca   # vérifier l'absence de fuites
./mesurer.sh                                # tableau des temps LCA / TH
```

Exemple de sortie de `sujet_th` :

```
0 -->["vingt-et-un" : 21]--E
1 --E
2 -->["un" : 1]--E
3 --E
4 -->["deux" : 2]-->["cinq" : 5]--E
5 -->["trois" : 3]--E
6 -->["quatre" : 4]--E
7 --E
8 --E
9 --E
10 -->["quatre-vingt-dix-neuf" : 99]--E
```

## Complexité

| | LCA (n couples) | TH (C cases, n couples) |
|---|---|---|
| Recherche, insertion, suppression | O(n) | O(1 + n/C) en moyenne |
| Taille, Détruire, parcours | O(n) | O(C + n) |

Avec 1000 cases et 100 000 clés possibles, la TH est environ 1000 fois plus
rapide que la LCA pour `evaluer_alea` (détails dans `LISEZ-MOI.txt`).

## Règles de style suivies

Imposées par le sujet : pas d'initialisation à la déclaration, pas de
`return`/`exit` dans une boucle, pas de `if` sans `else`, pas de `declare`.
