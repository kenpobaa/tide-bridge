#!/bin/bash
set -e

TOKEN_FILE="$HOME/.config/tide-wss/token"
BRIDGE_DIR="$HOME/tide-bridge"
MINER_DIR="$HOME/tide-miner/cpuminer-rplant-linux-x64-6.0.27"

if [ ! -s "$TOKEN_FILE" ]; then
  echo "Token tidak ditemukan."
  exit 1
fi

export TIDE_WSS_TOKEN="$(cat "$TOKEN_FILE")"

cd "$BRIDGE_DIR"
node bridge.js &
BRIDGE_PID=$!

cleanup() {
  kill "$BRIDGE_PID" 2>/dev/null || true
  unset TIDE_WSS_TOKEN
}
trap cleanup EXIT INT TERM

for i in {1..20}; do
  if (echo > /dev/tcp/127.0.0.1/3333) 2>/dev/null; then
    break
  fi
  sleep 1
done

cd "$MINER_DIR"

./cpuminer-rplant \
  -a yespowertide \
  -o stratum+tcp://127.0.0.1:3333 \
  -u tbc1q37jee8756qtc09t57nq3mvflnvcmrcrn7x4zwa.worker1 \
  -p x \
  --noauto
