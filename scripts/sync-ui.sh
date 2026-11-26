#!/bin/sh
# sync-ui.sh — Sincroniza la UI de Sea Shell al airootfs para construcción de ISO.
# Copia vendor/sea-shell/ui, assets y scripts a profiles/perfil-wayland/airootfs/root/.config/quickshell/sea-shell/
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/.."
VENDOR="$ROOT/vendor/sea-shell"
DEST="$ROOT/profiles/perfil-wayland/airootfs/root/.config/quickshell/sea-shell"

mkdir -p "$DEST"

cp -a "$VENDOR/ui/." "$DEST"/
cp -a "$VENDOR/assets/." "$DEST"/
cp -a "$VENDOR/scripts/." "$DEST"/
cp -a "$VENDOR/LICENSE" "$VENDOR/README.md" "$DEST"/

# Scripts .sh y .py ejecutables
find "$DEST" -type f \( -name '*.sh' -o -name '*.py' \) -exec chmod +x {} +

echo "Sincronizado: $VENDOR -> $DEST"
find "$DEST" -type f | wc -l | xargs echo "archivos:"
