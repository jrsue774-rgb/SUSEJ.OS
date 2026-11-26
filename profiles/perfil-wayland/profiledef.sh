#!/usr/bin/env bash
# shellcheck disable=SC2034

iso_name="susej"
iso_label="SUSEJ_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"
iso_publisher="SUSEJ OS"
iso_application="SUSEJ OS Live/Rescue DVD"
iso_version="2026.11.24-DIAGFIX2"
install_dir="susej"
bootmodes=('bios.syslinux'
           'uefi.systemd-boot')
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '3' '-b' '1M')
bootstrap_tarball_compression=('zstd' '-c' '-T0' '--auto-threads=logical' '--long' '-19')
kernel_params_aarch64="clk_ignore_unused pd_ignore_unused arm64.nopauth"
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/etc/locale.gen"]="0:0:644"
  ["/etc/locale.conf"]="0:0:644"
  ["/root"]="0:0:750"
  ["/root/.automated_script.sh"]="0:0:755"
  ["/root/.zprofile"]="0:0:644"
  ["/usr/local/bin/susej-diag.sh"]="0:0:755"
  ["/etc/systemd/system/susej-diag.service"]="0:0:644"
  ["/root/.gnupg"]="0:0:700"
  ["/usr/local/bin/choose-mirror"]="0:0:755"
  ["/usr/local/bin/Installation_guide"]="0:0:755"
  ["/usr/local/bin/livecd-sound"]="0:0:755"
)
