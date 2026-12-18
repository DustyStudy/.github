#!/usr/bin/env bash
# Installs the official actionlint release binary (Linux x86_64), checked against a pinned sha256.
# actionlint-py on PyPI is an sdist that downloads the binary at build time, so it can't be hash-pinned.
# Usage: scripts/install-actionlint.sh <bin dir>   (the dir must be on PATH for scripts/check.sh)
set -euo pipefail
version=1.7.12
sha256=8aca8db96f1b94770f1b0d72b6dddcb1ebb8123cb3712530b08cc387b349a3d8
dest=${1:?usage: install-actionlint.sh <bin dir>}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
tarball="actionlint_${version}_linux_amd64.tar.gz"
curl -fsSL -o "$tmp/$tarball" "https://github.com/rhysd/actionlint/releases/download/v${version}/${tarball}"
echo "${sha256}  $tmp/$tarball" | sha256sum -c --quiet -
mkdir -p "$dest"
tar -xzf "$tmp/$tarball" -C "$tmp" actionlint
install -m 0755 "$tmp/actionlint" "$dest/actionlint"
