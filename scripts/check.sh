#!/bin/sh
set -eu
want=$(gh release download darkirc-latest -p darkirc.sha256 -O - | cut -d' ' -f1)
updated=$(gh release view darkirc-latest --json assets \
    -q '.assets[] | select(.name == "darkirc.sha256") | .updatedAt')
age=$(( $(date +%s) - $(date -d "$updated" +%s) ))
fail=0
for host in $(scripts/hosts.sh); do
    if ! nc -z -w 10 "$host" 9600; then
        echo "$host: port 9600 unreachable"
        fail=1
        continue
    fi
    if ! have=$(ssh -o StrictHostKeyChecking=no -o ConnectTimeout=10 "root@$host" \
        sha256sum /usr/local/bin/darkirc | cut -d' ' -f1); then
        echo "$host: ssh failed"
        fail=1
        continue
    fi
    if [ "$have" = "$want" ]; then
        echo "$host: ok"
    elif [ "$age" -gt 129600 ]; then
        echo "$host: still on $have, release is $want"
        fail=1
    else
        echo "$host: not updated yet"
    fi
done
exit "$fail"
