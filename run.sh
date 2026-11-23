#!/bin/bash
# Lance Aplimath à partir du jar compilé (le compile s'il manque)
cd "$(dirname "$0")"
if [ -n "$(ss -tln 2>/dev/null | grep ':8080')" ]; then
    echo "Le port 8080 est occupé. Arrêt du processus..."
    ./kill.sh
    sleep 1
fi
JAR=$(ls target/aplimath-*.jar 2>/dev/null | head -n 1)
if [ -z "$JAR" ]; then
    echo "Jar introuvable. Compilation..."
    ./build.sh || exit 1
    JAR=$(ls target/aplimath-*.jar | head -n 1)
fi
echo "Lancement de Aplimath sur http://localhost:8080"
exec java -jar "$JAR"
