#!/bin/bash
# Compile Aplimath dans target/classes SANS réseau ni Maven :
# toutes les dépendances sont dans lib/ (Spring Boot 3.5.4, H2, ...).
# Java 21 obligatoire (variable APLIMATH_JAVA_HOME pour un autre chemin).
set -e
cd "$(dirname "$0")"
JAVA_HOME="${APLIMATH_JAVA_HOME:-/usr/lib/jvm/temurin-21-jdk}"
if [ ! -x "$JAVA_HOME/bin/javac" ]; then
    echo "JDK 21 introuvable dans $JAVA_HOME (définir APLIMATH_JAVA_HOME)." >&2
    exit 1
fi

echo "Compilation (Java 21, hors ligne)..."
# On ne supprime que les classes : les avatars envoyés (static/image/photo) sont conservés.
rm -rf target/classes/com
mkdir -p target/classes
find src/main/java -name '*.java' > target/sources.txt
# -parameters : nécessaire à Spring pour les @RequestParam / @PathVariable sans nom explicite.
"$JAVA_HOME/bin/javac" --release 21 -parameters -encoding UTF-8 \
    -cp "lib/*" -d target/classes @target/sources.txt
cp -r src/main/resources/. target/classes/
echo "Compilation terminée."
