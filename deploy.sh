#!/bin/sh
set -eu

LOG_FILE="vigie.log"
PATTERN='solo5-hvt.*vigie\.hvt'

start() {
    if pgrep -f "$PATTERN" > /dev/null; then
        echo "vigie is already running."
        exit 1
    fi

    nohup solo5-hvt --mem=64 --net:service=tap0 --block:history=disk.img vigie.hvt \
        --ipv4=10.0.0.2/24 --ipv4-gateway=10.0.0.1 \
        --interval=120 \
        --site pangolin=https://pangolino.khal1d.com \
        --site git=https://git.khal1d.com \
        --site pasteur=https://pasteur.khal1d.com \
        > "$LOG_FILE" 2>&1 &

    sleep 1
    kill -0 $! 2>/dev/null || { echo "vigie failed to start, see $LOG_FILE."; exit 1; }
}

stop() {
    pkill -f "$PATTERN" || { echo "vigie is not running."; exit 1; }
}

case "${1:-}" in
    "") start ;;
    stop) stop ;;
    *) echo "Usage: $0 [stop]"; exit 1 ;;
esac
