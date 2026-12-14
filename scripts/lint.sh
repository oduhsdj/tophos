#!/usr/bin/env bash
# TophOS — statik kontroller (Arch üzerinde shellcheck/luac önerilir)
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
    echo "==> luac (sözdizimi)"
    while IFS= read -r -d '' f; do
        if ! luac -p "$f"; then
            echo "  HATA: $f"
            fail=1
        fi
    done < <(find iso -name '*.lua' -print0)
else
    echo "==> luac yok, atlandı (pacman -S lua)"
fi

echo "==> Hyprland Lua yapısı"
HYPR_LUA=iso/airootfs/usr/share/tophos/shells/plain/skel/.config/hypr/hyprland.lua
for pattern in 'pcall(require, "display")' 'pcall(require, "user")'; do
    if ! grep -qF "$pattern" "$HYPR_LUA"; then
        echo "  EKSİK: $HYPR_LUA içinde '$pattern' yok"
        fail=1
    fi
done
# Kullanılan tüm Lua dosyaları profilde bulunmalı.
for f in \
    iso/airootfs/usr/share/tophos/shells/plain/skel/.config/hypr/display.lua \
    iso/airootfs/usr/share/tophos/shells/plain/skel/.config/hypr/user.lua \
    iso/airootfs/etc/tophos/session.lua; do
    [ -e "$f" ] || { echo "  EKSİK: $f"; fail=1; }
done

echo "==> JSON kontrolü"
if command -v jq >/dev/null; then
    jq empty iso/airootfs/usr/share/tophos/shells/plain/skel/.config/waybar/config.jsonc 2>/dev/null \
        || echo "  not: waybar config JSONC yorum içeriyor, jq katı modda uyarabilir."
fi

echo "==> Satır sonları (CRLF olmamalı)"
CRLF=$(grep -rIl $'\r' \
    --exclude-dir=.git --exclude-dir=out --exclude-dir=work --exclude-dir=artifact . 2>/dev/null || true)
if [ -n "$CRLF" ]; then
    echo "  CRLF bulundu:"
    printf '    %s\n' $CRLF
    fail=1
fi

echo "==> Gerekli dosyalar"
for f in \
    iso/profiledef.sh \
    iso/packages.x86_64 \
    iso/airootfs/usr/local/bin/tophos-installer \
    iso/airootfs/usr/local/bin/tophos-deploy-shell \
    iso/airootfs/usr/local/bin/tophos-welcome \
    iso/airootfs/usr/local/bin/tophos-drivers \
    iso/airootfs/usr/local/bin/tophos-session \
    iso/airootfs/usr/local/lib/tophos/postinstall \
    iso/airootfs/usr/local/lib/tophos/apply-display \
    iso/airootfs/usr/share/wayland-sessions/tophos-hyprland.desktop \
    iso/airootfs/usr/share/tophos/shells/plain/skel/.config/hypr/hyprland.lua \
    iso/airootfs/usr/share/tophos/shells/plain/skel/.config/hypr/display.lua \
    iso/airootfs/usr/share/tophos/wallpapers/tophos-dark.png; do
    [ -e "$f" ] || { echo "  EKSİK: $f"; fail=1; }
done

echo "==> profiledef izin tanımları"
# airootfs içindeki her çalıştırılabilir betik için bir izin satırı olmalı;
# aksi halde kurulan sistemde betik çalışmaz.
for f in iso/airootfs/usr/local/bin/* iso/airootfs/usr/local/lib/tophos/*; do
    rel=${f#iso/airootfs}
    if ! grep -qF "[\"$rel\"]" iso/profiledef.sh; then
        echo "  EKSİK izin tanımı: $rel"
        fail=1
    fi
done

if [ "$fail" -ne 0 ]; then
    echo "Kontroller başarısız." >&2
    exit 1
fi
echo "Tüm kontroller geçti."
