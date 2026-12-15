# TP N°2 — Linux & Scripting Bash (Module DevOps)

Université Abderrahmane Mira — Béjaïa · Département Informatique
Étudiant : **Brahim Bouchallal**

## Contenu du dépôt

| Fichier | Exercice | Rôle |
|---|---|---|
| `exercice1.sh` | 2.1 | Navigation, recherche (`find`, `grep`) et permissions (`chmod`, `chown`) |
| `logs/`, `data/` | 2.1 | Arborescence de test |
| `check_disk.sh` | 2.2 | Alerte si l'espace disque utilisé dépasse un seuil (80 % par défaut) |
| `backup.sh` | 2.3 | Archive horodatée d'un dossier + suppression des sauvegardes > 7 jours |
| `backup.log` | 2.3 / 2.4 | Journal généré par une exécution réelle de `backup.sh` |
| `crontab.txt` | 2.4 | Tâche cron (sortie de `crontab -l`) |
| `ci.sh` | 2.5 | Mini-pipeline CI : clone/pull, tests, journal horodaté, code de sortie |
| `ci.log` | 2.5 | Journal d'une exécution de `ci.sh` |
| `REPONSES.md` | — | Réponses aux questions de réflexion + commandes utilisées |
| `exercice4_cron.md` | 2.4 | Explication de la tâche cron + preuve d'exécution |
| `demo_sans_pipefail.sh` | 2.3 | Démo : `tar` en échec avec/sans `set -Eeuo pipefail` |
| `PUBLIER_SUR_GITHUB.md` | — | Étapes pour pousser le dépôt sur GitHub |

## Utilisation rapide

```bash
chmod +x *.sh
./exercice1.sh
./check_disk.sh          # seuil 80 %
./check_disk.sh 10       # seuil 10 % -> alerte
./backup.sh data         # sauvegarde le dossier data/ dans backups/
./ci.sh https://github.com/<utilisateur>/tp-bash.git
```

## Planification cron (exercice 2.4)

```bash
crontab -e
# ajouter :
0 2 * * * /home/<utilisateur>/tp-bash/backup.sh /home/<utilisateur>/tp-bash/data >> /home/<utilisateur>/tp-bash/backup.log 2>&1
crontab -l
tail -f ~/tp-bash/backup.log
```
