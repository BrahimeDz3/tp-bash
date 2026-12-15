#!/bin/bash
# Exercice 2.3 — Sauvegarde horodatée avec rotation (7 jours)
# Usage : ./backup.sh [DOSSIER_A_SAUVEGARDER] [DOSSIER_DESTINATION]
#   Par défaut : <dossier du script>/data  ->  <dossier du script>/backups
# Codes de sortie : 0 = succès, 1 = erreur

set -Eeuo pipefail

# Chemin absolu du dossier du script (indispensable pour cron)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

DOSSIER="${1:-$SCRIPT_DIR/data}"
DEST="${2:-$SCRIPT_DIR/backups}"
RETENTION_JOURS=7
HORODATAGE=$(date +%Y-%m-%d_%H-%M-%S)

log()    { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"; }
erreur() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] ERREUR : $*" >&2; }

# En cas d'échec d'une commande, on journalise la ligne fautive
trap 'erreur "échec à la ligne $LINENO (commande : $BASH_COMMAND)"' ERR

log "=== Début de la sauvegarde ==="

# 1. Vérification de l'existence du dossier source
if [ ! -d "$DOSSIER" ]; then
    erreur "le dossier '$DOSSIER' n'existe pas."
    exit 1
fi

# 2. Création du dossier de destination
mkdir -p "$DEST"

# 3. Création de l'archive horodatée
NOM_BASE=$(basename "$DOSSIER")
ARCHIVE="$DEST/backup_${NOM_BASE}_${HORODATAGE}.tar.gz"
tar -czf "$ARCHIVE" -C "$(dirname "$DOSSIER")" "$NOM_BASE"
log "Archive créée : $ARCHIVE ($(du -h "$ARCHIVE" | cut -f1))"

# 4. Suppression des sauvegardes de plus de 7 jours
SUPPRIMES=0
for fichier in "$DEST"/backup_*.tar.gz; do
    [ -e "$fichier" ] || continue   # aucun fichier ne correspond au motif
    if [ -n "$(find "$fichier" -mtime +"$RETENTION_JOURS")" ]; then
        rm -f "$fichier"
        log "Ancienne sauvegarde supprimée : $fichier"
        SUPPRIMES=$((SUPPRIMES + 1))
    fi
done
log "$SUPPRIMES ancienne(s) sauvegarde(s) supprimée(s) (rétention : $RETENTION_JOURS jours)."

log "=== Sauvegarde terminée avec succès ==="
exit 0
