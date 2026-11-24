#!/bin/bash
# Prépare le dossier d'installation Aplimath pour clé USB (Fedora), sans réseau.
# Java 21 est embarqué (runtime réduit créé par jlink).
#   ./package-usb.sh [destination] [--avec-donnees]
#   destination : dossier où créer aplimath/ (défaut : dist), ex. /run/media/$USER/MACLE
#   --avec-donnees : joint la base actuelle (comptes, scores, avatars) pour un premier
#                    déploiement ; elle n'écrase jamais des données déjà installées.
set -e
cd "$(dirname "$0")"
JAVA_HOME="${APLIMATH_JAVA_HOME:-/usr/lib/jvm/temurin-21-jdk}"

DEST="dist"
AVEC_DONNEES=0
for arg in "$@"; do
    case "$arg" in
        --avec-donnees) AVEC_DONNEES=1 ;;
        *) DEST="$arg" ;;
    esac
done
OUT="$DEST/aplimath"

if [ "$AVEC_DONNEES" = 1 ] && [ -n "$(ss -tln 2>/dev/null | grep ':8080')" ]; then
    echo "Arrêter Aplimath (./kill.sh) avant de copier la base de données." >&2
    exit 1
fi

./build.sh

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

echo "Création du Java 21 embarqué (jlink)..."
"$JAVA_HOME/bin/jlink" \
    --add-modules java.se,jdk.unsupported,jdk.crypto.ec,jdk.zipfs,jdk.management \
    --strip-debug --no-header-files --no-man-pages --compress=zip-6 \
    --output "$STAGE/jre"

mkdir -p "$STAGE/app"
cp -r target/classes "$STAGE/app/classes"
cp -r lib "$STAGE/app/lib"
cp deploiement/aplimath.sh "$STAGE/"
chmod +x "$STAGE/aplimath.sh"
cp icone/aplimath.svg "$STAGE/"

mkdir -p "$OUT"
rm -f "$OUT/aplimath.tar.gz" "$OUT/donnees.tar.gz"
echo "Archive du programme..."
tar -czf "$OUT/aplimath.tar.gz" -C "$STAGE" app jre aplimath.sh aplimath.svg
if [ "$AVEC_DONNEES" = 1 ]; then
    tar -czf "$OUT/donnees.tar.gz" --exclude='*.log' --exclude='*.pid' --exclude='*.trace.db' data
    echo "Données jointes."
fi
cp deploiement/installer.sh deploiement/LISEZMOI.txt "$OUT/"
sync

echo "Paquet prêt : $OUT ($(du -sh "$OUT" | cut -f1))"
echo "Sur le PC cible : bash <clé>/aplimath/installer.sh"
