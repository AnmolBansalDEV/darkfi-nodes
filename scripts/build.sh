#!/bin/sh
set -eu
ref=$1
out=$(realpath "$2")
target=${3:-darkirc}
repo=${4:-https://git.dark.fi/darkrenaissance/darkfi.git}
mkdir -p "$out"
docker run --rm -v "$out:/out" -e REF="$ref" -e TARGET="$target" -e REPO="$repo" \
    -e PICK="${PICK:-}" -e PICK_REPO="${PICK_REPO:-}" -e OWNER="$(id -u):$(id -g)" debian:12 sh -euc '
apt-get update -qq
apt-get install -y -qq git cmake make gcc g++ pkg-config curl ca-certificates \
    libasound2-dev libclang-dev libfontconfig1-dev liblzma-dev libssl-dev \
    libsqlcipher-dev libsqlite3-dev > /dev/null
curl -sSf https://sh.rustup.rs | sh -s -- -y -q --profile minimal
. "$HOME/.cargo/env"
git init -q /src
cd /src
git fetch -q --depth 1 "$REPO" "$REF" ||
    git fetch -q --depth 1 https://github.com/darkrenaissance/darkfi.git "$REF"
git checkout -q FETCH_HEAD
if [ -n "$PICK" ]; then
    git fetch -q --depth 2 "$PICK_REPO" "$PICK"
    git cherry-pick -n "$PICK"
    git diff --cached --stat
fi
[ "$TARGET" = darkirc ] || rustup target add wasm32-unknown-unknown
make "$TARGET"
if [ "$TARGET" = darkirc ]; then
    cp darkirc bin/darkirc/config/darkirc-clearnet.toml /out/
else
    cp "$TARGET" /out/
fi
chown -R "$OWNER" /out
'
