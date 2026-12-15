# Exercice 2.4 — Planification avec cron

## Tâche installée (`crontab -e`)

```cron
# minute heure jour_du_mois mois jour_de_semaine commande
0 2 * * * /home/claude/tp-bash/backup.sh /home/claude/tp-bash/data >> /home/claude/tp-bash/backup.log 2>&1
```

> Sur votre machine, remplacez `/home/claude/tp-bash` par le chemin absolu de **votre** dossier
> (obtenu avec `pwd`), par exemple `/home/brahim/tp-bash`.

- `0 2 * * *` : à 2h00, tous les jours, tous les mois, tous les jours de la semaine.
- `>> backup.log` : ajoute la sortie standard au journal (sans l'écraser).
- `2>&1` : redirige aussi les erreurs (stderr) vers le même fichier.

## Vérification

```bash
crontab -l          # affiche la tâche (voir crontab.txt)
tail -f backup.log  # suit le journal en temps réel
```

## Preuve d'exécution réelle par cron

Pour vérifier sans attendre 2h00, une entrée temporaire à la minute suivante
(`22 14 * * *`) a été ajoutée puis supprimée. Cron l'a exécutée ; on la voit dans `backup.log` :

```
[2026-12-15 14:22:01] === Début de la sauvegarde ===
[2026-12-15 14:22:01] Archive créée : /home/claude/tp-bash/backups/backup_data_2026-12-15_14-22-01.tar.gz (4.0K)
[2026-12-15 14:22:01] 0 ancienne(s) sauvegarde(s) supprimée(s) (rétention : 7 jours).
[2026-12-15 14:22:01] === Sauvegarde terminée avec succès ===
```
