# TIDE WSS Gateway Miner

Mining TIDE menggunakan cpuminer-rplant melalui koneksi WSS Gateway.

## Arsitektur

Google Cloud Shell -> Local TCP Bridge -> WSS -> Linode VPS -> Rplant Pool

## Persyaratan

- Linux x86_64
- Node.js dan npm
- Token autentikasi WSS dari VPS

## Instalasi

Clone repository:

    git clone https://github.com/kenpobaa/tide-bridge.git ~/tide-bridge
    cd ~/tide-bridge
    bash install.sh

Masukkan token WSS saat diminta.

Token disimpan secara lokal di:

    ~/.config/tide-wss/token

## Menjalankan Mining

    bash ~/tide-bridge/start-tide.sh

Untuk menghentikan mining, tekan Ctrl+C pada terminal miner.

## Konfigurasi

- Algorithm: yespowertide
- Miner: cpuminer-rplant 6.0.27
- Local bridge: 127.0.0.1:3333
- Gateway: wss://kirinambok.foo/mining
- Pool: asia.rplant.xyz:7059

## Keamanan

- Token WSS tidak disimpan di repository.
- Token disimpan secara lokal dengan permission terbatas.
- Bridge hanya mendengarkan pada 127.0.0.1.
- Jangan membagikan token WSS kepada orang lain.
