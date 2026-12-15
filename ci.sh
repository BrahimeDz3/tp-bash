#!/bin/bash
# Exercice 2.5 — Mini-pipeline CI (préfiguration CI/CD)
# Usage : ./ci.sh <URL_DU_DEPOT_GIT> [BRANCHE]
# Étapes : 1) clone ou mise à jour  2) vérifications  3) tests  4) rapport
# Codes de sortie : 0 = pipeline réussi, 1 = échec (étape indiquée dans ci.log)

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_URL="${1:-}"
BRANCHE="${2:-main}"
WORKSPACE="$SCRIPT_DIR/ci_workspace"
LOG_FILE="$SCRIPT_DIR/ci.log"

# ---------- Fonctions ----------
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [$1] $2" | tee -a "$LOG_FILE"
}

echec() {
    log "ERREUR" "$1"
    log "ERREUR" "=== PIPELINE ÉCHOUÉ ==="
    exit 1
}

trap 'echec "commande inattendue en échec ligne $LINENO : $BASH_COMMAND"' ERR

etape_recuperation() {
    log "INFO" "Étape 1/3 : récupération du code ($REPO_URL, branche $BRANCHE)"
    if [ -d "$WORKSPACE/.git" ]; then
        log "INFO" "Dépôt déjà présent -> git pull"
        git -C "$WORKSPACE" pull --ff-only origin "$BRANCHE" >>"$LOG_FILE" 2>&1 \
            || echec "git pull a échoué"
    else
        log "INFO" "Premier lancement -> git clone"
        git clone --branch "$BRANCHE" "$REPO_URL" "$WORKSPACE" >>"$LOG_FILE" 2>&1 \
            || echec "git clone a échoué (URL ou branche invalide ?)"
    fi
    log "INFO" "Commit testé : $(git -C "$WORKSPACE" log -1 --format='%h - %s')"
}

etape_verification() {
    log "INFO" "Étape 2/3 : vérification syntaxique des scripts (bash -n)"
    local nb=0
    for script in "$WORKSPACE"/*.sh; do
        [ -e "$script" ] || continue
        bash -n "$script" || echec "erreur de syntaxe dans $(basename "$script")"
        log "OK" "Syntaxe valide : $(basename "$script")"
        nb=$((nb + 1))
    done
    [ "$nb" -gt 0 ] || echec "aucun script .sh trouvé dans le dépôt"
}

etape_tests() {
    log "INFO" "Étape 3/3 : exécution des tests"
    local fichier
    for fichier in check_disk.sh backup.sh REPONSES.md; do
        [ -f "$WORKSPACE/$fichier" ] || echec "test : fichier requis absent ($fichier)"
        log "OK" "Fichier présent : $fichier"
    done
    # Test fonctionnel : check_disk.sh doit renvoyer 0 avec un seuil de 100 %
    if "$WORKSPACE/check_disk.sh" 100 >>"$LOG_FILE" 2>&1; then
        log "OK" "Test fonctionnel check_disk.sh 100 -> code 0"
    else
        echec "test fonctionnel check_disk.sh 100 a échoué"
    fi
    # Test : check_disk.sh doit refuser un argument invalide (code != 0)
    if ! "$WORKSPACE/check_disk.sh" abc >>"$LOG_FILE" 2>&1; then
        log "OK" "Test argument invalide check_disk.sh abc -> code non nul"
    else
        echec "check_disk.sh accepte un argument invalide"
    fi
}

# ---------- Programme principal ----------
if [ -z "$REPO_URL" ]; then
    echo "Usage : $0 <URL_DU_DEPOT_GIT> [BRANCHE]" >&2
    exit 1
fi

DEBUT=$(date +%s)
log "INFO" "=== DÉBUT DU PIPELINE CI ==="
etape_recuperation
etape_verification
etape_tests
log "INFO" "=== PIPELINE RÉUSSI en $(( $(date +%s) - DEBUT )) s ==="
exit 0
