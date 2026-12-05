#!/usr/bin/env bash
# shellcheck disable=SC2034

iso_name="susej"
iso_label="SUSEJ_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"
iso_publisher="SUSEJ"
iso_application="SUSEJ Live"
iso_version="$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y.%m.%d)-shell0.5"
install_dir="susej"
bootmodes=('bios.syslinux'
           'uefi.systemd-boot')
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '3' '-b' '1M')
bootstrap_tarball_compression=('zstd' '-c' '-T0' '--auto-threads=logical' '--long' '-19')
# espacio escribible de la sesión live (tmpfs): 2 GB en vez de 256 MB; solo ocupa RAM al usarse
kernel_params_x86_64="cow_spacesize=2G"
kernel_params_aarch64="clk_ignore_unused pd_ignore_unused arm64.nopauth"
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/root"]="0:0:750"
  ["/root/.automated_script.sh"]="0:0:755"
  ["/root/.gnupg"]="0:0:700"
  ["/usr/local/bin/choose-mirror"]="0:0:755"
  ["/usr/local/bin/Installation_guide"]="0:0:755"
  ["/usr/local/bin/livecd-sound"]="0:0:755"
  ["/usr/local/bin/susej-audio-diag"]="0:0:755"
  ["/usr/local/bin/susej-audio-start"]="0:0:755"
  ["/root/.config/quickshell/susej/scripts/"]="0:0:755"
)
