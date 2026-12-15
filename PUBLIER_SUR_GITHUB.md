# Publier ce dossier sur GitHub (5 minutes)

Le dossier contient déjà un dépôt Git avec un commit par exercice (`git log --oneline`).

1. Sur https://github.com/new : nom du dépôt **`tp-bash`**, public, **sans** README, .gitignore ni licence → *Create repository*.
2. Dans un terminal, dans ce dossier :

```bash
cd tp-bash
chmod +x *.sh data/mon_script.sh       # (au cas où les droits auraient été perdus en décompressant)
git config user.name  "Brahim Bouchallal"
git config user.email "votre-email-github@exemple.com"   # l'e-mail de VOTRE compte GitHub
git remote add origin https://github.com/<VOTRE_PSEUDO>/tp-bash.git
git branch -M main
git push -u origin main
```

GitHub demande un **token** à la place du mot de passe :
*Settings → Developer settings → Personal access tokens → Tokens (classic) → Generate*, cocher `repo`.

3. Lien à mettre dans le formulaire : `https://github.com/<VOTRE_PSEUDO>/tp-bash`

## (Conseillé) Rejouer le TP sur votre machine

```bash
./exercice1.sh
./check_disk.sh ; ./check_disk.sh 10
./backup.sh "$PWD/data" >> "$PWD/backup.log" 2>&1
crontab -e    # coller la ligne de exercice4_cron.md avec VOTRE chemin absolu (pwd)
crontab -l > crontab.txt
./ci.sh https://github.com/<VOTRE_PSEUDO>/tp-bash.git
git add -A && git commit -m "Exécution sur ma machine" && git push
```
