#!/usr/bin/env bash
set -euo pipefail

VERSION="6.0.27"
APP_DIR="$HOME/tide-bridge"
MINER_BASE="$HOME/tide-miner"
MINER_DIR="$MINER_BASE/cpuminer-rplant-linux-x64-$VERSION"
TOKEN_DIR="$HOME/.config/tide-wss"
TOKEN_FILE="$TOKEN_DIR/token"

echo "===== TIDE WSS INSTALLER ====="

# Periksa arsitektur
ARCH="$(uname -m)"
if [ "$ARCH" != "x86_64" ]; then
  echo "ERROR: Installer ini membutuhkan Linux x86_64."
  exit 1
fi

# Periksa Node.js dan npm
command -v node >/dev/null 2>&1 || {
  echo "ERROR: Node.js belum terpasang."
  exit 1
}
command -v npm >/dev/null 2>&1 || {
  echo "ERROR: npm belum terpasang."
  exit 1
}

# Pasang dependensi bridge jika belum tersedia
cd "$APP_DIR"

if [ ! -d node_modules/ws ]; then
  echo "[1/4] Memasang dependensi..."
  npm ci --omit=dev
else
  echo "[1/4] Dependensi ws sudah tersedia."
fi

# Unduh miner jika belum tersedia
if [ ! -x "$MINER_DIR/cpuminer-rplant" ]; then
  echo "[2/4] Mengunduh cpuminer-rplant $VERSION..."

  mkdir -p "$MINER_BASE"
  TMP_FILE="$(mktemp)"

  trap 'rm -f "$TMP_FILE"' EXIT

  curl -fL --retry 3 \
    "https://github.com/rplant-pool/cpuminer-rplant/releases/download/$VERSION/cpuminer-rplant-linux-x64-$VERSION.tar.gz" \
    -o "$TMP_FILE"

  tar -xzf "$TMP_FILE" -C "$MINER_BASE"
  rm -f "$TMP_FILE"
  trap - EXIT
else
  echo "[2/4] Miner $VERSION sudah tersedia."
fi

# Pastikan binary miner tersedia
if [ ! -x "$MINER_DIR/cpuminer-rplant" ]; then
  echo "ERROR: Binary miner tidak ditemukan."
  exit 1
fi

# Siapkan token WSS
echo "[3/4] Memeriksa token WSS..."

mkdir -p "$TOKEN_DIR"
chmod 700 "$TOKEN_DIR"

if [ ! -s "$TOKEN_FILE" ]; then
  echo "Masukkan token WSS dari VPS Linode."
  read -r -s -p "Token: " TOKEN
  echo

  if [ -z "$TOKEN" ]; then
    echo "ERROR: Token tidak boleh kosong."
    exit 1
  fi

  printf '%s' "$TOKEN" > "$TOKEN_FILE"
  unset TOKEN
  chmod 600 "$TOKEN_FILE"
else
  echo "Token lokal sudah tersedia. Tidak diubah."
fi

echo "[4/4] Memeriksa konfigurasi..."

chmod 700 "$APP_DIR/start-tide.sh"

echo
echo "================================"
echo "INSTALASI BERHASIL"
echo "================================"
echo "Bridge : $APP_DIR"
echo "Miner  : $MINER_DIR"
echo "Token  : tersimpan secara lokal"
echo
echo "Untuk mulai mining:"
echo "bash ~/tide-bridge/start-tide.sh"
echo
echo "Jangan jalankan perintah start jika miner sudah aktif."
