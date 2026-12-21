#!/bin/sh
set -eu
ref=$(cat kit.ref)
base=https://raw.githubusercontent.com/AnmolBansalDEV/darkfi/$ref
for f in contrib/deploy/darkirc.yml contrib/deploy/vultr/main.tf \
    contrib/init/systemd/darkirc.service bin/darkirc/config/darkirc-clearnet.toml; do
    mkdir -p "kit/$(dirname "$f")"
    curl -fsSL --connect-timeout 10 --max-time 60 --retry 5 --retry-all-errors -o "kit/$f" "$base/$f"
done
curl -fsSL --connect-timeout 10 --max-time 60 --retry 5 --retry-all-errors -o kit/faucetbot.py \
    "https://raw.githubusercontent.com/AnmolBansalDEV/darkfi/$(cat faucet.ref)/bin/darkirc/script/bots/faucetbot.py"
