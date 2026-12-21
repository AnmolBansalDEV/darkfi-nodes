#!/bin/sh
set -eu
gpg_dec() { printf '%s' "$STATE_PASSPHRASE" | gpg -q --batch --pinentry-mode loopback --passphrase-fd 0 -d -o "$2" "$1"; }
gpg_enc() { printf '%s' "$STATE_PASSPHRASE" | gpg -q --batch --yes --pinentry-mode loopback --passphrase-fd 0 --symmetric --cipher-algo AES256 -o "$2" "$1"; }
mkdir -p secrets
case "$1" in
decrypt)
    for f in onion/*.tar.gpg; do
        [ -e "$f" ] || continue
        host=$(basename "$f" .tar.gpg)
        mkdir -p "secrets/onion/$host"
        gpg_dec "$f" "secrets/$host.tar"
        tar -xf "secrets/$host.tar" -C "secrets/onion/$host"
        rm "secrets/$host.tar"
    done
    if [ -e faucet/wallet.tar.gz.gpg ]; then
        gpg_dec faucet/wallet.tar.gz.gpg secrets/faucet-wallet.tar.gz
        gpg_dec faucet/wallet-pass.gpg secrets/faucet-wallet-pass
    fi
    ;;
encrypt)
    for d in secrets/fetched/onion/*/; do
        [ -d "$d" ] || continue
        host=$(basename "$d")
        [ -e "${d}hs_ed25519_secret_key" ] || continue
        if [ -e "onion/$host.tar.gpg" ]; then
            for f in hostname hs_ed25519_public_key hs_ed25519_secret_key; do
                if ! cmp -s "$d$f" "secrets/onion/$host/$f"; then
                    echo "$host: onion keys differ from the backup, not overwriting it"
                    exit 1
                fi
            done
            continue
        fi
        mkdir -p onion
        tar -cf "secrets/$host.tar" -C "$d" hostname hs_ed25519_public_key hs_ed25519_secret_key
        gpg_enc "secrets/$host.tar" "onion/$host.tar.gpg"
        rm "secrets/$host.tar"
        echo "$host: backed up onion $(cat "${d}hostname")"
    done
    ;;
esac
