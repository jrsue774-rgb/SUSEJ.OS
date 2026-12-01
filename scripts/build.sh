#!/usr/bin/env bash
# SUSEJ — construye la ISO.  Uso: pkexec /ruta/scripts/build.sh
# 1) copia susej-shell (configs/) al perfil: airootfs/root/.config/quickshell/susej
# 2) borra work/ (temporales de mkarchiso; si no, reutiliza pasos viejos)
# 3) mkarchiso → out/   (las ISOs existentes no se tocan si cambia el nombre)
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
dest="$root/archiso/airootfs/root/.config/quickshell/susej"

rm -rf "$dest"
mkdir -p "$(dirname "$dest")"
cp -a "$root/configs/quickshell/susej" "$dest"
echo "susej-shell copiada a $dest"

rm -rf "$root/work"
mkarchiso -v -w "$root/work" -o "$root/out" "$root/archiso"
