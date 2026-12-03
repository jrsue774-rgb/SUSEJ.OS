# SUSEJ — inicia Hyprland solo en tty1.
# Sin `exec`: si Hyprland falla o sale, queda la terminal.
# Arrancar con «susej.nogui» en la línea del kernel para quedarse en terminal.
if [[ -z "$WAYLAND_DISPLAY" && "$(tty)" == /dev/tty1 ]] && ! grep -qw susej.nogui /proc/cmdline; then
  export XDG_SESSION_TYPE=wayland
  export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/0}"
  [[ -d "$XDG_RUNTIME_DIR" ]] || install -d -m 700 "$XDG_RUNTIME_DIR"
  # audio en la sesión de root (registro: /tmp/susej-audio.log); en segundo plano, sin retrasar Hyprland
  export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=$XDG_RUNTIME_DIR/bus}"
  /usr/local/bin/susej-audio-start &!
  if systemd-detect-virt -q; then
    export SUSEJ_VM=1                    # hyprland.lua: sin blur/sombras
    export WLR_NO_HARDWARE_CURSORS=1
  fi
  start-hyprland -- --i-am-really-stupid > /tmp/hyprland.log 2>&1
  echo "Hyprland terminó. Registro: /tmp/hyprland.log — escribe «start-hyprland -- --i-am-really-stupid» para reintentar."
fi
