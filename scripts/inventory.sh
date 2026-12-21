#!/bin/sh
set -eu
addrs=$(tofu -chdir=fleet output -raw hosts)
want=$(grep -o '"[a-z]*"' fleet/fleet.auto.tfvars | wc -l)
have=$(printf '%s\n' "$addrs" | grep -c . || true)
if [ "$have" != "$want" ]; then
    echo "fleet has $have hosts, fleet.auto.tfvars lists $want regions"
    exit 1
fi
{
    echo "[darkirc]"
    printf '%s\n' "$addrs" | grep . || true
    echo
    echo "[darkirc:vars]"
    echo "darkirc_tor=true"
} > hosts
