#!/bin/bash
# Exercice 2.2 — Vérification de l'espace disque
# Usage : ./check_disk.sh [SEUIL]   (SEUIL en %, 80 par défaut)
# Codes de sortie : 0 = OK, 1 = seuil dépassé, 2 = argument invalide

SEUIL=${1:-80}

# Vérifie que le seuil est un entier entre 0 et 100
if ! [[ "$SEUIL" =~ ^[0-9]+$ ]] || [ "$SEUIL" -gt 100 ]; then
    echo "Erreur : le seuil doit être un entier entre 0 et 100 (reçu : '$SEUIL')." >&2
    exit 2
fi

# df / -> 2e ligne, 5e colonne (ex : 42%), puis suppression du '%'
UTILISATION=$(df / | awk 'NR==2 {print $5}' | tr -d '%')

echo "Espace disque utilisé sur / : ${UTILISATION}% (seuil : ${SEUIL}%)"

if [ "$UTILISATION" -ge "$SEUIL" ]; then
    echo "ALERTE : l'utilisation du disque (${UTILISATION}%) dépasse le seuil de ${SEUIL}% !"
    exit 1
fi

echo "OK : utilisation du disque sous le seuil."
exit 0
