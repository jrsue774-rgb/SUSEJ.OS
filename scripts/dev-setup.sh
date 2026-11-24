#!/usr/bin/env bash
# SUSEJ OS — dev-setup.sh
# Perfiles: web | editors | services | full
# Selector de WM: --wm hyprland | i3
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="${SCRIPT_DIR}/../logs"
LOG_FILE="${LOG_DIR}/dev-setup.log"
mkdir -p "$LOG_DIR"

log() {
  local nivel="$1"; shift
  local linea
  linea="$(date '+%Y-%m-%d %H:%M:%S') [$nivel] $*"
  echo "$linea" | tee -a "$LOG_FILE"
}

error() { log "ERROR" "$*"; exit 1; }

PERFIL=""
WM=""
SIMULAR=false

uso() {
  cat <<EOF
Uso: $0 --profile web|editors|services|full --wm hyprland|i3 [--dry-run]
  --profile  Conjunto de paquetes a instalar.
  --wm       Gestor de ventanas de la edición.
  --dry-run  Muestra los paquetes sin instalar.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --profile) PERFIL="${2:-}"; shift 2 ;;
    --wm) WM="${2:-}"; shift 2 ;;
    --dry-run) SIMULAR=true; shift ;;
    -h|--help) uso; exit 0 ;;
    *) error "Argumento desconocido: $1" ;;
  esac
done

[[ -n "$PERFIL" ]] || { uso; error "Falta --profile"; }
[[ -n "$WM" ]] || { uso; error "Falta --wm"; }

case "$PERFIL" in
  web|editors|services|full) ;;
  *) error "Perfil inválido: $PERFIL (use web|editors|services|full)" ;;
esac
case "$WM" in
  hyprland|i3) ;;
  *) error "WM inválido: $WM (use hyprland|i3)" ;;
esac

# 1. Detectar Arch Linux
[[ -r /etc/os-release ]] || error "No se pudo leer /etc/os-release"
grep -q '^ID=arch$' /etc/os-release || error "Este sistema no es Arch Linux (ID != arch)"
log "INFO" "Sistema Arch Linux detectado"

# 2. Verificar pacman
command -v pacman >/dev/null 2>&1 || error "No se encontró pacman"
log "INFO" "pacman encontrado"

# 3. Definir paquetes por módulos
PAQUETES=()

modulo_comun() {
  PAQUETES+=(git vim nano curl wget rsync base-devel btop)
}

modulo_editors() {
  PAQUETES+=(neovim lazygit yazi vscodium)
}

modulo_web() {
  PAQUETES+=(nodejs npm php composer)
}

modulo_services() {
  PAQUETES+=(nginx mariadb postgresql openssh)
}

modulo_wm() {
  if [[ "$WM" == "hyprland" ]]; then
    PAQUETES+=(hyprland waybar rofi kitty mako swaylock swaybg thunar)
  else
    PAQUETES+=(i3-wm polybar rofi picom alacritty thunar feh)
  fi
}

modulo_comun
modulo_wm
case "$PERFIL" in
  web)      modulo_web ;;
  editors)  modulo_editors ;;
  services) modulo_services ;;
  full)     modulo_web; modulo_editors; modulo_services ;;
esac

# 4. Ejecutar o simular
log "INFO" "Perfil=$PERFIL WM=$WM Paquetes=${#PAQUETES[@]}"
if $SIMULAR; then
  log "INFO" "MODO SIMULACIÓN — no se instala nada"
  printf '%s\n' "${PAQUETES[@]}"
  exit 0
fi

if [[ $EUID -ne 0 ]]; then
  if command -v pkexec >/dev/null 2>&1; then
    log "INFO" "Se solicitará autorización con pkexec"
    exec pkexec pacman -S --needed --noconfirm --noprogressbar "${PAQUETES[@]}"
  else
    error "Se requieren permisos de root (no hay sudo/pkexec)"
  fi
fi

pacman -S --needed --noconfirm --noprogressbar "${PAQUETES[@]}"
log "INFO" "Instalación finalizada"
