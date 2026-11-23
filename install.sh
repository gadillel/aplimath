#!/bin/bash
# Installe proprement le lanceur "Primaire Maths" pour l'utilisateur courant :
#   - l'icône dans ~/.local/share/icons/hicolor/scalable/apps/
#   - l'entrée de menu dans ~/.local/share/applications/aplimath.desktop
# À lancer depuis le dossier du projet (celui-ci doit rester à son emplacement).
set -e
cd "$(dirname "$0")"
BASE="$(pwd)"

ICON_SRC="$BASE/icone/aplimath.svg"
ICON_DEST="$HOME/.local/share/icons/hicolor/scalable/apps/aplimath.svg"
APPS_DIR="$HOME/.local/share/applications"

mkdir -p "$(dirname "$ICON_DEST")" "$APPS_DIR"
chmod +x run.sh kill.sh build.sh
cp "$ICON_SRC" "$ICON_DEST"
sed -e "s|__INSTALL_DIR__|$BASE|g" aplimath.desktop > "$APPS_DIR/aplimath.desktop"

echo "Icône installée : $ICON_DEST"
echo "Lanceur installé : $APPS_DIR/aplimath.desktop"
echo "Exécutable lancé : $BASE/run.sh"
echo
echo "Réactualisez le menu du bureau (déconnexion/connexion, ou :"
echo "  update-desktop-database ~/.local/share/applications)"
echo "L'application sera disponible sous le nom « Primaire Maths »."
