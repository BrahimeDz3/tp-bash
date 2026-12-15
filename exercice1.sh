#!/bin/bash
# Exercice 2.1 — Navigation, recherche et permissions
# Exécuter depuis la racine du dépôt tp-bash : ./exercice1.sh

echo "=== 1. Création de l'arborescence logs/ et data/ ==="
mkdir -p logs data
echo "[INFO] démarrage de l'application" > logs/app1.log
echo "[INFO] connexion utilisateur"      > logs/app2.log
echo "[WARN] mémoire faible"             > logs/system.log
echo "id,nom,note"                       > data/etudiants.csv
echo "1,Ali,15"                         >> data/etudiants.csv
echo "Fichier de configuration"          > data/config.txt
# Fichier ancien (simulé à 10 jours) pour tester find -mtime +7
touch -d "10 days ago" data/ancien.txt logs/ancien.log
ls -lh logs data

echo; echo "=== 2. Liste des fichiers .log du dossier logs/ ==="
ls -lh logs/*.log

echo; echo "=== 3. Fichiers modifiés il y a plus de 7 jours ==="
find . -path ./.git -prune -o -type f -mtime +7 -print

echo; echo "=== 4a. Recherche du mot « erreur » dans les .log (avant ajout) ==="
grep -ri "erreur" --include="*.log" . || echo "Aucune occurrence trouvée."

echo; echo "=== 4b. Ajout du mot « erreur » dans logs/app1.log ==="
echo "[ERROR] erreur de connexion à la base de données" >> logs/app1.log

echo; echo "=== 4c. Nouvelle recherche (après ajout) ==="
grep -ri "erreur" --include="*.log" .

echo; echo "=== 5. Script exécutable uniquement par son propriétaire ==="
cat > data/mon_script.sh <<'SCRIPT'
#!/bin/bash
echo "Bonjour, je ne suis exécutable que par mon propriétaire."
SCRIPT
chmod 700 data/mon_script.sh          # rwx------ (équivalent : chmod u+x,go-rwx)
chown "$(id -un)" data/mon_script.sh  # le propriétaire est l'utilisateur courant
ls -l data/mon_script.sh
./data/mon_script.sh

echo; echo "=== Démo question de réflexion : chmod 644 ==="
cp data/mon_script.sh /tmp/test644.sh && chmod 644 /tmp/test644.sh
ls -l /tmp/test644.sh
/tmp/test644.sh 2>&1 || echo "-> Permission refusée : 644 = rw-r--r--, pas de bit x."
rm -f /tmp/test644.sh
