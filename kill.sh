#!/bin/bash
# Tue le processus qui occupe le port 8080
PORT=${1:-8080}
PID=$(ss -tlnp 2>/dev/null | awk -v p=":$PORT" '$4 ~ p {match($0, /pid=([0-9]+)/, m); print m[1]}' | head -1)
if [ -n "$PID" ]; then
    echo "Port $PORT occupe par le PID $PID -> kill"
    kill "$PID"
    # Laisse à Spring/H2 le temps de fermer proprement la base : un kill -9 pendant
    # l'écriture du fichier data/aplimath.mv.db peut le corrompre.
    for _ in $(seq 1 20); do
        kill -0 "$PID" 2>/dev/null || break
        sleep 1
    done
    if kill -0 "$PID" 2>/dev/null; then
        echo "Arrêt trop long, kill -9"
        kill -9 "$PID" 2>/dev/null
    fi
    echo "Processus $PID terminé"
else
    echo "Port $PORT libre"
fi
