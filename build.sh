#!/usr/bin/env bash
# TophOS — ISO derleme betiği
# Gereksinim: Arch Linux (veya archlinux konteyneri), archiso paketi, root.
set -Eeuo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
PROFILE="$ROOT/iso"
WORK="${WORK:-$ROOT/work}"
OUT="${OUT:-$ROOT/out}"
KEEP_WORK=0
DO_CLEAN=0
ORIG_ARGS=("$@")

usage() {
    cat <<EOF
Kullanım: sudo ./build.sh [seçenekler]

Seçenekler:
  -c, --clean     work/ ve out/ dizinlerini temizle
  -k, --keep      derleme çalışma dizinini (work/) koru
  -o, --out DIR   ISO çıktı dizini (varsayılan: $OUT)
  -w, --work DIR  geçici çalışma dizini (varsayılan: $WORK)
  -h, --help      bu yardımı göster

Örnek:
  sudo ./build.sh
  sudo ./build.sh --clean
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        -c|--clean) DO_CLEAN=1; shift ;;
        -k|--keep) KEEP_WORK=1; shift ;;
        -o|--out)
            [ $# -ge 2 ] || { echo "-o/--out için dizin gerekli." >&2; exit 1; }
            OUT=$2; shift 2 ;;
        -w|--work)
            [ $# -ge 2 ] || { echo "-w/--work için dizin gerekli." >&2; exit 1; }
            WORK=$2; shift 2 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Bilinmeyen seçenek: $1" >&2; usage; exit 1 ;;
    esac
done

if [ "$(id -u)" -ne 0 ]; then
    if command -v sudo >/dev/null 2>&1; then
        exec sudo --preserve-env=WORK,OUT "$0" "${ORIG_ARGS[@]}"
    fi
    echo "mkarchiso root gerektirir. Betiği sudo ile çalıştır." >&2
    exit 1
fi

if [ "$DO_CLEAN" -eq 1 ]; then
    echo "==> work/ ve out/ temizleniyor"
    rm -rf "$WORK" "$OUT"
fi

missing=()
for cmd in mkarchiso xorriso mksquashfs; do
    command -v "$cmd" >/dev/null || missing+=("$cmd")
done
if [ "${#missing[@]}" -gt 0 ]; then
    cat >&2 <<EOF
Eksik araçlar: ${missing[*]}

Arch Linux'ta şunları kur:
  sudo pacman -S --needed archiso

Diğer dağıtımlarda derlemek için:
  ./scripts/build-in-container.sh
EOF
    exit 1
fi

for f in "$PROFILE/profiledef.sh" "$PROFILE/packages.x86_64" \
         "$PROFILE/airootfs/usr/local/bin/tophos-installer" \
         "$PROFILE/airootfs/usr/share/tophos/wallpapers/tophos-dark.png"; do
    [ -f "$f" ] || { echo "Profil dosyası eksik: $f" >&2; exit 1; }
done

mkdir -p "$OUT"
echo "==> TophOS ISO derleniyor"
echo "    Profil : $PROFILE"
echo "    Çalışma: $WORK"
echo "    Çıktı  : $OUT"

cleanup() {
    if [ "$KEEP_WORK" -eq 0 ] && [ -d "$WORK" ]; then
        echo "==> Çalışma dizini temizleniyor (koru: --keep)"
        rm -rf "$WORK"
    fi
}
trap cleanup EXIT

mkarchiso -v -w "$WORK" -o "$OUT" "$PROFILE"

echo
echo "==> Tamamlandı:"
ls -lh "$OUT"/*.iso
if command -v sha256sum >/dev/null; then
    for iso in "$OUT"/*.iso; do
        name=$(basename "$iso")
        ( cd "$OUT" && sha256sum "$name" | tee "$name.sha256" )
    done
else
    echo "UYARI: sha256sum bulunamadı; checksum üretilemedi." >&2
fi
