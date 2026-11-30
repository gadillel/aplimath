#!/bin/bash
# Prépare (ou met à jour) le dossier d'installation Aplimath sur une clé USB (Fedora), sans réseau.
# Java 21 est embarqué (runtime réduit créé par jlink).
#   ./package-usb.sh [destination] [--avec-donnees]
#   sans destination : détecte les clés montées dans /run/media/$USER, propose un choix
#                      s'il y en a plusieurs, puis demande confirmation.
#   destination : dossier où créer aplimath/, ex. dist ou /run/media/$USER/MACLE
#   --avec-donnees : joint la base actuelle (comptes, scores, avatars) pour un premier
#                    déploiement ; elle n'écrase jamais des données déjà installées.
# Une version déjà présente sur la clé est remplacée. Les données du PC où Aplimath est
# installé (comptes, scores) ne sont jamais touchées par installer.sh.
set -e
cd "$(dirname "$0")"
JAVA_HOME="${APLIMATH_JAVA_HOME:-/usr/lib/jvm/temurin-21-jdk}"

DEST=""
AVEC_DONNEES=0
for arg in "$@"; do
    case "$arg" in
        --avec-donnees) AVEC_DONNEES=1 ;;
        *) DEST="$arg" ;;
    esac
done

confirmer() {  # confirmer "question" -> 0 si oui
    local rep
    read -r -p "$1 [o/N] " rep
    [[ "$rep" =~ ^[oOyY] ]]
}

decrire_cle() {  # nom, système de fichiers, place libre
    local fs libre
    fs="$(findmnt -no FSTYPE -T "$1" 2>/dev/null)"
    libre="$(df -h --output=avail "$1" 2>/dev/null | tail -1 | tr -d ' ')"
    echo "$(basename "$1") ($fs, $libre libres)"
}

if [ -z "$DEST" ]; then
    CLES=()
    for d in /run/media/"$USER"/*/; do
        [ -d "$d" ] && mountpoint -q "$d" && CLES+=("${d%/}")
    done
    case ${#CLES[@]} in
        0)
            echo "Aucune clé USB détectée dans /run/media/$USER."
            echo "Brancher la clé (et l'ouvrir une fois dans Fichiers pour la monter), ou"
            echo "indiquer une destination : ./package-usb.sh dist"
            exit 1 ;;
        1)
            DEST="${CLES[0]}"
            echo "Clé USB détectée : $(decrire_cle "$DEST")" ;;
        *)
            echo "Plusieurs clés USB détectées :"
            NOMS=()
            for c in "${CLES[@]}"; do NOMS+=("$(decrire_cle "$c")"); done
            PS3="Numéro de la clé : "
            select nom in "${NOMS[@]}"; do
                [ -n "$nom" ] && DEST="${CLES[$((REPLY - 1))]}" && break
                echo "Choix invalide."
            done
            [ -n "$DEST" ] || exit 1 ;;
    esac
    INTERACTIF=1
fi
OUT="$DEST/aplimath"

mkdir -p "$DEST" 2>/dev/null || true
if [ ! -w "$DEST" ] || { [ -e "$OUT" ] && [ ! -w "$OUT" ]; }; then
    echo "Pas le droit d'écrire sur $DEST." >&2
    echo "Une clé formatée en ext4 appartient à root au départ ; une seule fois :" >&2
    echo "    sudo chown $USER: \"$DEST\"" >&2
    exit 1
fi

if [ -f "$OUT/aplimath.tar.gz" ]; then
    echo "Une version d'Aplimath est déjà sur la clé ($(date -r "$OUT/aplimath.tar.gz" '+%d/%m/%Y %H:%M')) :"
    echo "elle sera MISE À JOUR."
else
    echo "Aplimath sera copié dans $OUT."
fi
if [ "$AVEC_DONNEES" = 1 ]; then
    echo "La base de ce PC sera jointe (copiée sur un PC cible seulement s'il n'a encore aucune donnée)."
fi
if [ "${INTERACTIF:-0}" = 1 ] && ! confirmer "OK ?"; then
    echo "Annulé."
    exit 1
fi

if [ "$AVEC_DONNEES" = 1 ] && [ -n "$(ss -tln 2>/dev/null | grep ':8080')" ]; then
    echo "Arrêter Aplimath (./kill.sh) avant de copier la base de données." >&2
    exit 1
fi

./build.sh

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"; rm -f "$OUT"/*.tmp' EXIT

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
# Écrire dans des .tmp puis renommer : si la copie est interrompue (clé retirée,
# disque plein), l'ancienne version sur la clé reste utilisable.
echo "Archive du programme (copie sur la clé, patienter)..."
tar -czf "$OUT/aplimath.tar.gz.tmp" -C "$STAGE" app jre aplimath.sh aplimath.svg
if [ "$AVEC_DONNEES" = 1 ]; then
    tar -czf "$OUT/donnees.tar.gz.tmp" --exclude='*.log' --exclude='*.pid' --exclude='*.trace.db' data
fi
cp deploiement/installer.sh "$OUT/installer.sh.tmp"
cp deploiement/LISEZMOI.txt "$OUT/LISEZMOI.txt.tmp"
sync
mv -f "$OUT/aplimath.tar.gz.tmp" "$OUT/aplimath.tar.gz"
if [ "$AVEC_DONNEES" = 1 ]; then
    mv -f "$OUT/donnees.tar.gz.tmp" "$OUT/donnees.tar.gz"
    echo "Données jointes."
else
    rm -f "$OUT/donnees.tar.gz"  # ancienne base jointe : périmée
fi
mv -f "$OUT/installer.sh.tmp" "$OUT/installer.sh"
chmod +x "$OUT/installer.sh" 2>/dev/null || true
mv -f "$OUT/LISEZMOI.txt.tmp" "$OUT/LISEZMOI.txt"
sync

echo "Paquet prêt : $OUT ($(du -sh "$OUT" | cut -f1))"
echo "Sur le PC cible : bash $OUT/installer.sh"
echo "(les comptes et scores déjà installés sur ce PC sont conservés)"
case "$DEST" in
    /run/media/*) echo "Avant de retirer la clé : l'éjecter depuis Fichiers (ou umount \"$DEST\")." ;;
esac
