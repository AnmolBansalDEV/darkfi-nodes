#!/bin/sh
set -eu
out=$(realpath "$1")
for image in debian:12 debian:13; do
    docker run --rm -v "$out:/b:ro" "$image" sh -euc '
apt-get update -qq
apt-get install -y -qq libsqlite3-0 ca-certificates > /dev/null
! ldd /b/darkirc | grep "not found"
/b/darkirc --version
mkdir -p /root/.config/darkfi
sed -e "s|^inbound = .*|inbound = []|" -e "s|^external_addrs = .*|external_addrs = []|" \
    /b/darkirc-clearnet.toml > /root/.config/darkfi/darkirc_config.toml
timeout 300 /b/darkirc > /tmp/log 2>&1 &
until grep -q "Event DAG synced successfully" /tmp/log; do
    kill -0 $! 2> /dev/null || { cat /tmp/log; exit 1; }
    sleep 5
done
echo "'"$image"': synced"
'
done
