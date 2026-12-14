#!/usr/bin/env bash
# TophOS — airootfs özelleştirmesi (mkarchiso tarafından chroot içinde çalıştırılır)
set -Eeuo pipefail

echo "[TophOS] Canlı ortam hazırlanıyor..."

# --- Ortak iskelet: düz TophOS Hyprland masaüstü ---
install -d -m 755 /etc/skel
cp -a /usr/share/tophos/shells/plain/skel/. /etc/skel/

# --- Canlı kullanıcı ---
if ! id toph >/dev/null 2>&1; then
    # GROUPS bash'in yerleşik dizisidir; gölgelememek için başka ad kullan.
    USER_GROUPS=""
    for g in wheel video audio storage power network optical lp input rfkill; do
        getent group "$g" >/dev/null && USER_GROUPS="${USER_GROUPS:+$USER_GROUPS,}$g"
    done
    useradd -m -G "$USER_GROUPS" -s /bin/bash toph
fi
printf 'toph:toph\n' | chpasswd
chown -R toph:toph /home/toph

# --- Dil / saat ---
locale-gen
ln -sf /usr/share/zoneinfo/Europe/Istanbul /etc/localtime

# --- Kimlik (os-release paket dosyasıyla çakışmaması için burada yazılır) ---
cat > /usr/lib/os-release <<'EOF'
NAME="TophOS"
PRETTY_NAME="TophOS"
ID=tophos
ID_LIKE=arch
BUILD_ID=rolling
ANSI_COLOR="38;2;198;242;107"
HOME_URL="https://github.com/oduhsdj/tophos"
SUPPORT_URL="https://github.com/oduhsdj/tophos/issues"
BUG_REPORT_URL="https://github.com/oduhsdj/tophos/issues"
LOGO=tophos
EOF
ln -sfn ../usr/lib/os-release /etc/os-release

# --- Anahtar halkası (kurulum sırasında AUR/pacman için) ---
if [ ! -f /etc/pacman.d/gnupg/trustdb.gpg ]; then
    pacman-key --init
    pacman-key --populate archlinux
fi

# --- Servisler ---
systemctl enable sddm.service NetworkManager.service bluetooth.service
systemctl enable vboxservice.service >/dev/null 2>&1 || true
# Grafik oturum açılmazsa Ctrl+Alt+F2 ile canlı TTY'ye düşülebilsin.
systemctl enable getty@tty2.service
systemctl set-default graphical.target

# --- Yazı tipi önbelleği ---
fc-cache -f >/dev/null 2>&1 || true

# --- İzinler ---
chmod 755 /usr/local/bin/tophos-* 2>/dev/null || true
chmod 755 /usr/local/lib/tophos/postinstall /usr/local/lib/tophos/apply-display 2>/dev/null || true
chmod 755 /usr/local/lib/tophos/lib.sh 2>/dev/null || true
chmod 440 /etc/sudoers.d/10-toph-live /etc/sudoers.d/10-wheel 2>/dev/null || true

echo "[TophOS] Canlı ortam hazır."
