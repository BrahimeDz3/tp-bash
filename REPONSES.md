# TP N°2 — Linux & Scripting Bash : réponses aux questions de réflexion

**Étudiant :** Brahim Bouchallal — Module DevOps — Université Abderrahmane Mira, Béjaïa

---

## Exercice 2.1 — Que donne `chmod 644` sur un fichier ? Est-il exécutable par son propriétaire ?

`chmod 644` donne les droits `rw-r--r--` :

| Chiffre | Concerné | Calcul | Droits |
|---|---|---|---|
| 6 | propriétaire (u) | 4 (r) + 2 (w) | lecture + écriture |
| 4 | groupe (g) | 4 (r) | lecture seule |
| 4 | autres (o) | 4 (r) | lecture seule |

**Non, le fichier n'est pas exécutable, même par son propriétaire** : aucun des trois chiffres
ne contient la valeur 1 (bit `x`). Lancer `./script.sh` renvoie `Permission denied`
(démontré à la fin de `exercice1.sh`, voir `exercice1_sortie.txt`). On peut toujours le lancer
avec `bash script.sh`, car c'est alors `bash` qui est exécuté et qui se contente de *lire* le
fichier. Pour le rendre exécutable par le propriétaire seul : `chmod 744` (`rwxr--r--`) ou
`chmod 700` (`rwx------`, utilisé dans l'exercice).

---

## Exercice 2.2 — Pourquoi des guillemets autour de `"$UTILISATION"` dans le test `if` ?

Sans guillemets, Bash remplace la variable par sa valeur **puis découpe le résultat en mots**
avant d'appeler `[`. Si la variable est vide (par exemple `df` a échoué ou le `awk` n'a rien
extrait), le test devient `[ -ge 80 ]` : il manque un opérande, et on obtient l'erreur
`unary operator expected`. Si la valeur contient des espaces ou des caractères comme `*`, elle
est découpée en plusieurs arguments ou développée en noms de fichiers, et le test casse aussi.

Avec les guillemets, `"$UTILISATION"` reste **toujours un seul argument**, même vide (`[ "" -ge 80 ]`).
L'erreur devient claire (`integer expression expected`) au lieu d'un comportement imprévisible.
Mettre les variables entre guillemets est une bonne pratique de robustesse en Bash.

---

## Exercice 2.3 — Que se passe-t-il si on enlève `set -Eeuo pipefail` et que `tar` échoue ?

**Oui, le script continue à tort.** Par défaut, Bash ignore le code de retour d'une commande
et passe à la ligne suivante. Si `tar` échoue (dossier illisible, disque plein, chemin faux),
le script continue : il passe à la rotation, peut **supprimer les anciennes sauvegardes** alors
que la nouvelle n'existe pas, affiche « Sauvegarde terminée avec succès » et se termine avec
le code **0**. Cron et l'administrateur croient donc que tout va bien : c'est une **erreur silencieuse**,
la pire en production. On le voit avec `demo_sans_pipefail.sh` (voir `demo_sans_pipefail_sortie.txt`) :

```
--- SANS set -Eeuo pipefail ---
tar a échoué (code 2) mais le script continue...
Sauvegarde terminée avec succès
Code de sortie du script : 0
--- AVEC set -Eeuo pipefail ---
Code de sortie du script : 2
```

Rôle de chaque option :
- `-e` : arrête le script dès qu'une commande échoue (code ≠ 0) ;
- `-u` : toute variable non définie est une erreur (évite par exemple un `rm -rf "$DOSSIER/"*` avec une variable vide) ;
- `-o pipefail` : un pipeline échoue si **n'importe quelle** commande échoue, pas seulement la dernière (sinon `tar ... | gzip` cacherait l'échec de `tar`) ;
- `-E` : le `trap ... ERR` est hérité par les fonctions, pour journaliser la ligne fautive.

---

## Exercice 2.4 — Pourquoi cron nécessite-t-il des chemins absolus ?

Cron n'exécute pas la tâche dans **notre session terminal** mais dans un environnement minimal :
- le **répertoire courant** est le répertoire personnel (`$HOME`), pas le dossier où l'on a testé
  le script : `./backup.sh` ou `data/` ne désignent donc plus les bons fichiers ;
- le **`PATH` est réduit** (souvent `/usr/bin:/bin` seulement) : des commandes dans
  `/usr/local/bin`, `~/bin`, etc. ne sont pas trouvées ;
- le `.bashrc` / `.profile` n'est **pas chargé** : pas d'alias, pas de variables d'environnement
  personnalisées, et le shell par défaut est souvent `/bin/sh`.

Dans le terminal, les chemins relatifs marchent car ils sont résolus par rapport au dossier
courant et à notre `PATH` complet. Avec cron, ce contexte n'existe pas. On utilise donc des
chemins absolus dans la crontab (script, arguments, fichier de log). Dans `backup.sh`, le
dossier du script est en plus calculé avec `SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"`
pour être indépendant du répertoire de lancement.

---

## Exercice 2.5 — Comment transformer `ci.sh` en vrai pipeline CI ? Quels points de défaillance gérer ?

**Étapes à ajouter :**
1. **Déclenchement automatique** à chaque `push` / *pull request* (webhook, GitHub Actions, GitLab CI, Jenkins) au lieu d'un lancement manuel ;
2. **Environnement isolé et reproductible** : exécution dans un conteneur Docker propre ;
3. **Analyse statique / lint** : `shellcheck` sur les scripts, formatage, et **analyse de sécurité** (secrets, dépendances) ;
4. **Installation des dépendances** et **build** (compilation, image Docker) ;
5. **Vrais tests** : tests unitaires (par exemple `bats` pour Bash), tests d'intégration, couverture de code ;
6. **Artefacts** : archivage du build et des rapports de tests, versionnage (tag) ;
7. **Déploiement** (CD) en préproduction puis en production, avec possibilité de **rollback** ;
8. **Notification** du résultat (e-mail, Slack, statut sur GitHub) et **nettoyage** du workspace.

**Points de défaillance à gérer avec des codes de retour** (chacun doit arrêter le pipeline avec un code ≠ 0 et un message clair) :
- argument manquant ou URL invalide (déjà géré : `[ -z "$REPO_URL" ]` → `exit 1`) ;
- échec réseau ou authentification au `git clone` / `git pull`, conflit lors du pull ;
- erreur de syntaxe dans un script (`bash -n`), échec du lint ;
- dépendance introuvable, échec du build ;
- **test en échec** (le cas le plus important : le code ne doit pas être livré) ;
- échec du déploiement → rollback ;
- *timeout* d'une étape, disque plein, permission refusée.

On peut aussi utiliser des **codes distincts par étape** (par exemple 1 = récupération, 2 = lint,
3 = tests, 4 = déploiement) pour savoir immédiatement où le pipeline a échoué. C'est le code de
sortie global qui permet à l'outil CI d'afficher le build en vert ou en rouge.

---

## Récapitulatif des commandes de l'exercice 2.1

```bash
mkdir -p tp-bash/logs tp-bash/data                     # 1. arborescence
ls -lh logs/*.log                                      # 2. fichiers .log
find . -type f -mtime +7                               # 3. modifiés il y a plus de 7 jours
grep -ri "erreur" --include="*.log" .                  # 4. recherche (aucun résultat)
echo "[ERROR] erreur de connexion" >> logs/app1.log    #    ajout du mot
grep -ri "erreur" --include="*.log" .                  #    nouvelle recherche -> trouvé
chmod 700 data/mon_script.sh                           # 5. exécutable par le propriétaire seul
chown "$(id -un)" data/mon_script.sh
```
