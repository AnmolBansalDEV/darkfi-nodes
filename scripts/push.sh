#!/bin/sh
set -eu
for _ in 1 2 3 4 5; do
    git push && exit 0
    sleep 5
    git pull -q --rebase
done
exit 1
