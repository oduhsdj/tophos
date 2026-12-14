#!/usr/bin/env bash
# shellcheck disable=SC2034
# TophOS — archiso profil tanımı
# https://wiki.archlinux.org/title/Archiso

iso_name="tophos"
iso_label="TOPHOS_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"
iso_publisher="TophOS Project"
iso_application="TophOS Live / Kurulum Ortamı"
iso_version="$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y.%m.%d)"
install_dir="tophos"
buildmodes=('iso')
bootmodes=('bios.syslinux'
           'uefi.systemd-boot')
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '15' '-b' '1M')
bootstrap_tarball_compression=('zstd' '-c' '-T0' '--auto-threads=logical' '--long' '-19')

file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/etc/gshadow"]="0:0:400"
  ["/etc/sudoers"]="0:0:440"
  ["/etc/sudoers.d"]="0:0:750"
  ["/etc/sudoers.d/10-wheel"]="0:0:440"
  ["/etc/sudoers.d/10-toph-live"]="0:0:440"
  ["/root"]="0:0:750"
  ["/root/customize_airootfs.sh"]="0:0:755"
  ["/usr/local/bin/tophos-installer"]="0:0:755"
  ["/usr/local/bin/tophos-welcome"]="0:0:755"
  ["/usr/local/bin/tophos-deploy-shell"]="0:0:755"
  ["/usr/local/bin/tophos-pending-setup"]="0:0:755"
  ["/usr/local/bin/tophos-pending-run"]="0:0:755"
  ["/usr/local/bin/tophos-power"]="0:0:755"
  ["/usr/local/bin/tophos-drivers"]="0:0:755"
  ["/usr/local/bin/tophos-session"]="0:0:755"
  ["/usr/local/lib/tophos/postinstall"]="0:0:755"
  ["/usr/local/lib/tophos/lib.sh"]="0:0:755"
  ["/usr/local/lib/tophos/apply-display"]="0:0:755"
)
