#!/bin/bash
# Recompile puis lance Aplimath (hors ligne, Java 21)
cd "$(dirname "$0")"
JAVA_HOME="${APLIMATH_JAVA_HOME:-/usr/lib/jvm/temurin-21-jdk}"
if [ -n "$(ss -tln 2>/dev/null | grep ':8080')" ]; then
    echo "Le port 8080 est occupé. Arrêt du processus..."
    ./kill.sh
    sleep 1
fi
./build.sh || exit 1
echo "Lancement de Aplimath sur http://localhost:8080"
exec "$JAVA_HOME/bin/java" -cp "target/classes:lib/*" com.aplimath.AplimathApplication
