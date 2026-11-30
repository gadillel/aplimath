#!/bin/bash
# Lanceur Aplimath installé (Java 21 embarqué dans jre/).
#   aplimath.sh        démarre le serveur si besoin puis ouvre le navigateur
#   aplimath.sh stop   arrête le serveur
cd "$(dirname "$(readlink -f "$0")")"
PORT=8080
URL="http://localhost:$PORT"
PIDFILE="data/aplimath.pid"
mkdir -p data

port_ouvert() { (exec 3<>"/dev/tcp/127.0.0.1/$PORT") 2>/dev/null; }

if [ "$1" = "stop" ]; then
    PID="$(cat "$PIDFILE" 2>/dev/null)"
    if [ -n "$PID" ] && kill "$PID" 2>/dev/null; then
        # Attendre l'arrêt propre (20 s max) : couper H2 en pleine écriture corrompt la base.
        for _ in $(seq 1 20); do
            kill -0 "$PID" 2>/dev/null || break
            sleep 1
        done
        kill -0 "$PID" 2>/dev/null && kill -9 "$PID" 2>/dev/null
        echo "Aplimath arrêté."
    else
        echo "Aplimath ne tournait pas."
    fi
    rm -f "$PIDFILE"
    exit 0
fi

if ! port_ouvert; then
    nohup jre/bin/java -cp "app/classes:app/lib/*" com.aplimath.AplimathApplication \
        > data/aplimath.log 2>&1 &
    echo $! > "$PIDFILE"
    # Attendre que le serveur réponde (60 s max)
    for _ in $(seq 1 60); do
        port_ouvert && break
        if ! kill -0 "$(cat "$PIDFILE")" 2>/dev/null; then
            echo "Échec du démarrage, voir $(pwd)/data/aplimath.log" >&2
            exit 1
        fi
        sleep 1
    done
fi
xdg-open "$URL" >/dev/null 2>&1 &
