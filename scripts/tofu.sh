#!/bin/sh
set -eu
v=1.13.11
f=tofu_${v}_linux_amd64.tar.gz
cd "$(mktemp -d)"
curl -fsSLO "https://github.com/opentofu/opentofu/releases/download/v$v/$f"
curl -fsSLO "https://github.com/opentofu/opentofu/releases/download/v$v/tofu_${v}_SHA256SUMS"
grep " $f\$" "tofu_${v}_SHA256SUMS" | sha256sum -c
tar xzf "$f" tofu
sudo install -m 755 tofu /usr/local/bin/tofu
