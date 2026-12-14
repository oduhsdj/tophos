#!/usr/bin/env bash
# TophOS — temel statik kontroller (Arch üzerinde shellcheck/luac önerilir)
set -Eeuo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
cd "$ROOT"
fail=0

mapfile -t SH_FILES < <(
    find . -type f -name '*.sh' -not -path './work/*' -not -path './out/*'
    find iso/airootfs/usr/local/bin iso/airootfs/usr/local/lib/tophos -type f
)

echo "==> bash -n"
for f in "${SH_FILES[@]}"; do
    if ! bash -n "$f"; then
        echo "  HATA: $f"
        fail=1
    fi
done

if command -v shellcheck >/dev/null; then
    echo "==> shellcheck"
    shellcheck -S warning "${SH_FILES[@]}" || fail=1
else
    echo "==> shellcheck yok, atlandı (pacman -S shellcheck)"
fi

if command -v luac >/dev/null; then
    echo "==> luac"
    while IFS= read -r -d '' f; do
        luac -p "$f" || fail=1
    done < <(find iso -name '*.lua' -print0)
else
    echo "==> luac yok, atlandı (pacman -S lua)"
fi

echo "==> JSON kontrolü"
if command -v jq >/dev/null; then
    jq empty iso/airootfs/usr/share/tophos/shells/plain/skel/.config/waybar/config.jsonc 2>/dev/null \
        || echo "  not: waybar config JSONC yorum içeriyor, jq katı modda uyarabilir."
fi

echo "==> Gerekli dosyalar"
for f in \
    iso/profiledef.sh \
    iso/packages.x86_64 \
    iso/airootfs/usr/local/bin/tophos-installer \
    iso/airootfs/usr/local/bin/tophos-deploy-shell \
    iso/airootfs/usr/local/bin/tophos-welcome \
    iso/airootfs/usr/local/bin/tophos-drivers \
    iso/airootfs/usr/local/lib/tophos/postinstall \
    iso/airootfs/usr/local/lib/tophos/apply-display \
    iso/airootfs/usr/share/tophos/shells/plain/skel/.config/hypr/display.lua \
    iso/airootfs/usr/share/tophos/wallpapers/tophos-dark.png; do
    [ -e "$f" ] || { echo "  EKSİK: $f"; fail=1; }
done

if [ "$fail" -ne 0 ]; then
    echo "Kontroller başarısız." >&2
    exit 1
fi
echo "Tüm kontroller geçti."
