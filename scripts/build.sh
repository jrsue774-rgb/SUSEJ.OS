#!/usr/bin/env bash
# SUSEJ OS — build.sh
# Construye una ISO con mkarchiso a partir de un perfil del repositorio.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
OUT_DIR="${ROOT}/out"

uso() {
  cat <<EOF
Uso: $0 perfil-wayland|perfil-x11
  Construye la ISO en ${OUT_DIR}
EOF
}

[[ $# -eq 1 ]] || { uso; exit 1; }
PERFIL="$1"
case "$PERFIL" in
  perfil-wayland|perfil-x11) ;;
  *) echo "ERROR: perfil desconocido: $PERFIL" >&2; uso; exit 1 ;;
esac

PROFILE_DIR="${ROOT}/profiles/${PERFIL}"
[[ -f "${PROFILE_DIR}/profiledef.sh" ]] || { echo "ERROR: falta ${PROFILE_DIR}/profiledef.sh" >&2; exit 1; }

command -v mkarchiso >/dev/null 2>&1 || { echo "ERROR: no se encontró mkarchiso (instala archiso)" >&2; exit 1; }

mkdir -p "$OUT_DIR"
# mkarchiso usa './work' como directorio de trabajo: situarse en la raíz del
# proyecto evita que con pkexec acabe trabajando en /root o en /tmp (tmpfs).
cd "$ROOT"
echo "Construyendo ISO del perfil: $PERFIL"
echo "Salida: $OUT_DIR"
mkarchiso -v -o "$OUT_DIR" "$PROFILE_DIR"
echo "ISO terminada en: $OUT_DIR"
