#!/bin/bash
# Lance Aplimath (utilisé par le lanceur « Primaire Maths ») ; compile seulement si nécessaire.
# Hors ligne, Java 21.
cd "$(dirname "$0")"
JAVA_HOME="${APLIMATH_JAVA_HOME:-/usr/lib/jvm/temurin-21-jdk}"
if [ -n "$(ss -tln 2>/dev/null | grep ':8080')" ]; then
    echo "Le port 8080 est occupé. Arrêt du processus..."
    ./kill.sh
    sleep 1
fi
if [ ! -f target/classes/com/aplimath/AplimathApplication.class ]; then
    echo "Classes introuvables. Compilation..."
    ./build.sh || exit 1
fi
echo "Lancement de Aplimath sur http://localhost:8080"
exec "$JAVA_HOME/bin/java" -cp "target/classes:lib/*" com.aplimath.AplimathApplication
