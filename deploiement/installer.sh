#!/bin/bash
# Installe ou met à jour Aplimath depuis la clé USB, pour l'utilisateur courant.
# Aucun réseau, aucun droit administrateur, aucun Java requis sur le PC.
#   bash installer.sh                 installer / mettre à jour
#   bash installer.sh --desinstaller  retirer le programme (les données sont conservées)
set -e
SRC="$(dirname "$(readlink -f "$0")")"
DEST="$HOME/.local/share/aplimath"
APPS="$HOME/.local/share/applications"
ICONS="$HOME/.local/share/icons/hicolor/scalable/apps"

# Arrêter une version en cours d'exécution
[ -x "$DEST/aplimath.sh" ] && "$DEST/aplimath.sh" stop >/dev/null 2>&1 || true

if [ "$1" = "--desinstaller" ]; then
    rm -rf "$DEST/app" "$DEST/jre" "$DEST/aplimath.sh" "$DEST/aplimath.svg"
    rm -f "$APPS/aplimath.desktop" "$ICONS/aplimath.svg"
    echo "Aplimath désinstallé. Données conservées dans $DEST/data"
    echo "(supprimer ce dossier pour tout effacer)."
    exit 0
fi

echo "Installation dans $DEST ..."
mkdir -p "$DEST" "$APPS" "$ICONS"
# Copie de sécurité de la base (comptes, scores) avant toute mise à jour
if [ -f "$DEST/data/aplimath.mv.db" ]; then
    mkdir -p "$DEST/data/old"
    cp "$DEST/data/aplimath.mv.db" "$DEST/data/old/avant-mise-a-jour.mv.db"
    echo "Base actuelle sauvegardée dans $DEST/data/old/avant-mise-a-jour.mv.db"
fi
# Remplacer le programme ; ne jamais toucher à data/ (comptes, scores, avatars)
rm -rf "$DEST/app" "$DEST/jre"
tar -xzf "$SRC/aplimath.tar.gz" -C "$DEST"

if [ -f "$SRC/donnees.tar.gz" ]; then
    if [ -d "$DEST/data" ] && [ -n "$(ls -A "$DEST/data" 2>/dev/null)" ]; then
        echo "Données déjà présentes sur ce PC : celles de la clé ne sont PAS copiées."
    else
        tar -xzf "$SRC/donnees.tar.gz" -C "$DEST"
        echo "Données de la clé copiées."
    fi
fi

cp "$DEST/aplimath.svg" "$ICONS/aplimath.svg"
cat > "$APPS/aplimath.desktop" <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=Primaire Maths
Comment=Exercices de mathématiques
Exec=$DEST/aplimath.sh
Icon=aplimath
Terminal=false
Categories=Education;Math;
Actions=arreter;

[Desktop Action arreter]
Name=Arrêter Primaire Maths
Exec=$DEST/aplimath.sh stop
EOF
update-desktop-database "$APPS" >/dev/null 2>&1 || true

echo "Terminé. « Primaire Maths » est dans le menu des applications."
echo "Premier compte : admin / admin (s'il s'agit d'une nouvelle installation)."
