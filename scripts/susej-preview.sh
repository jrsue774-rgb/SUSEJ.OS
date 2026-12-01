#!/usr/bin/env bash
# SUSEJ — vista previa de susej-shell en una ventana (KDE u otro escritorio).
#   susej-preview.sh                 → ventana redimensionable (responsive en vivo)
#   susej-preview.sh 800x600         → tamaño lógico fijo
#   susej-preview.sh 800x600 x.png   → guarda captura y sale
set -euo pipefail
dir="$(cd "$(dirname "$0")/.." && pwd)/configs/quickshell/susej"
export SUSEJ_PREVIEW="${1:-auto}"
[[ -n "${2:-}" ]] && export SUSEJ_SHOT="$(realpath -m "$2")"
exec qs -p "$dir"
