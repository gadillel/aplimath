#!/bin/bash
# Lance l'application Aplimath (clean + compile + run)
cd "$(dirname "$0")"
if [ -n "$(ss -tln 2>/dev/null | grep ':8080')" ]; then
    echo "Le port 8080 est occupé. Arrêt du processus..."
    ./kill.sh
    sleep 1
fi
echo "Compilation et lancement..."
mvn clean spring-boot:run
