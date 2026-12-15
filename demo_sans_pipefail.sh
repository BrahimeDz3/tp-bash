#!/bin/bash
# Démonstration pour la question de réflexion 2.3 :
# comportement d'un tar qui échoue AVEC et SANS set -Eeuo pipefail.

echo "--- SANS set -Eeuo pipefail ---"
bash -c '
  tar -czf /tmp/demo.tar.gz /chemin/inexistant 2>/dev/null
  echo "tar a échoué (code $?) mais le script continue..."
  echo "Sauvegarde terminée avec succès"   # message MENSONGER
'
echo "Code de sortie du script : $?"

echo; echo "--- AVEC set -Eeuo pipefail ---"
bash -c '
  set -Eeuo pipefail
  tar -czf /tmp/demo.tar.gz /chemin/inexistant 2>/dev/null
  echo "Cette ligne ne sera jamais affichée"
'
echo "Code de sortie du script : $?"
rm -f /tmp/demo.tar.gz
