#!/usr/bin/env bash
# TophOS ortak yardımcı işlevler. Kaynak olarak yüklenir (source).

TOPHOS_LOG="${TOPHOS_LOG:-/var/log/tophos-setup.log}"

tophos_log() {
    local line
    line="[$(date '+%Y-%m-%d %H:%M:%S')] $*"
    printf '%s\n' "$line" >&2
    printf '%s\n' "$line" >>"$TOPHOS_LOG" 2>/dev/null || true
}

tophos_die() {
    tophos_log "HATA: $*"
    exit 1
}

tophos_require_root() {
    [ "$(id -u)" -eq 0 ] || tophos_die "Bu betik root olarak çalıştırılmalı."
}

tophos_online() {
    curl -fsSL --max-time 8 https://archlinux.org/ >/dev/null 2>&1 \
        || curl -fsSL --max-time 8 https://geo.mirror.pkgbuild.com/ >/dev/null 2>&1
}

tophos_user_home() {
    local user=$1
    getent passwd "$user" | cut -d: -f6
}

# run_as_user <kullanıcı> <komut...>
run_as_user() {
    local user=$1
    shift
    local home
    home=$(tophos_user_home "$user") || tophos_die "$user kullanıcısı bulunamadı."
    [ -d "$home" ] || tophos_die "Ev dizini yok: $home"

    runuser -u "$user" -- env \
        HOME="$home" \
        USER="$user" \
        LOGNAME="$user" \
        SHELL=/bin/bash \
        PATH="/usr/local/sbin:/usr/local/bin:/usr/bin:/bin" \
        XDG_CONFIG_HOME="$home/.config" \
        XDG_CACHE_HOME="$home/.cache" \
        XDG_DATA_HOME="$home/.local/share" \
        XDG_STATE_HOME="$home/.local/state" \
        bash -lc "$*"
}

# Geçici olarak parolasız sudo verir. Çağıran betik çıkışta silmelidir.
tophos_temp_sudo() {
    local user=$1
    local file=/etc/sudoers.d/99-tophos-temp
    printf '%s ALL=(ALL:ALL) NOPASSWD: ALL\n' "$user" >"$file"
    chmod 440 "$file"
}

tophos_write_desktop_marker() {
    local choice=$1 user=$2
    printf '%s\n' "$choice" >/etc/tophos/desktop
    printf '%s\n' "$user" >/etc/tophos/desktop-user
}

tophos_mark_ready() {
    local choice=$1
    install -d -m 755 /var/lib/tophos
    printf '%s %s\n' "$choice" "$(date '+%Y-%m-%d %H:%M:%S')" >/var/lib/tophos/shell-ready
    rm -f /etc/tophos/pending-desktop /etc/tophos/pending-reason /tmp/tophos-pending.started
    # Bekleyen kurulum tamamlandı; parolasız yükseltme kuralına artık gerek yok.
    rm -f /etc/sudoers.d/20-tophos-deploy
}

tophos_chown_home() {
    local user=$1
    local home
    home=$(tophos_user_home "$user")
    chown -R "$user:$user" "$home"
}
