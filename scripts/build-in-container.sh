#!/usr/bin/env bash
# TophOS — Linux/macOS üzerinde konteyner ile ISO derleme.
# Windows'ta Docker Desktop ile loop cihazları gerektiğinden önerilmez;
# WSL2 içinde bir Arch kurulumu veya bir Linux VM kullan.
set -Eeuo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
ENGINE="${ENGINE:-}"

if [ -z "$ENGINE" ]; then
    if command -v podman >/dev/null; then ENGINE=podman
    elif command -v docker >/dev/null; then ENGINE=docker
    else echo "podman veya docker bulunamadı." >&2; exit 1
    fi
fi

echo "==> $ENGINE ile archlinux:latest imajında derleniyor"
exec "$ENGINE" run --rm -it \
    --privileged \
    --network host \
    --security-opt label=disable \
    -v "$ROOT:/build" \
    -w /build \
    archlinux:latest \
    bash -lc 'pacman -Syu --needed --noconfirm archiso && ./build.sh "$@"' -- "$@"
