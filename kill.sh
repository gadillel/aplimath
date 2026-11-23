#!/bin/bash
# Tue le processus qui occupe le port 8080
PORT=${1:-8080}
PID=$(ss -tlnp 2>/dev/null | awk -v p=":$PORT" '$4 ~ p {match($0, /pid=([0-9]+)/, m); print m[1]}' | head -1)
if [ -n "$PID" ]; then
    echo "Port $PORT occupe par le PID $PID -> kill"
    kill "$PID"
    sleep 1
    kill -9 "$PID" 2>/dev/null
    echo "Processus $PID terminé"
else
    echo "Port $PORT libre"
fi
