# SUSEJ — inicia Hyprland solo en tty1.
# Sin `exec`: si Hyprland falla o sale, queda la terminal.
# Arrancar con «susej.nogui» en la línea del kernel para quedarse en terminal.
if [[ -z "$WAYLAND_DISPLAY" && "$(tty)" == /dev/tty1 ]] && ! grep -qw susej.nogui /proc/cmdline; then
  export XDG_SESSION_TYPE=wayland
  export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/0}"
  [[ -d "$XDG_RUNTIME_DIR" ]] || install -d -m 700 "$XDG_RUNTIME_DIR"
  # audio: PipeWire + WirePlumber + pipewire-pulse en la sesión de root (registro: /tmp/susej-audio.log)
  export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=$XDG_RUNTIME_DIR/bus}"
  if systemctl --user show-environment >/dev/null 2>&1; then
    systemctl --user import-environment XDG_RUNTIME_DIR DBUS_SESSION_BUS_ADDRESS 2>/dev/null
    systemctl --user start pipewire.service wireplumber.service pipewire-pulse.service >>/tmp/susej-audio.log 2>&1 \
      && echo "audio: servicios de usuario arrancados" >>/tmp/susej-audio.log
  else
    # sin gestor de usuario de systemd (p. ej. sin sesión de logind): se arrancan a mano
    echo "audio: sin systemd --user, PipeWire se arranca a mano" >>/tmp/susej-audio.log
    if ! pgrep -u 0 -x pipewire >/dev/null; then
      pipewire >>/tmp/susej-audio.log 2>&1 &!
      sleep 1
      wireplumber >>/tmp/susej-audio.log 2>&1 &!
      pipewire-pulse >>/tmp/susej-audio.log 2>&1 &!
    fi
  fi
  if systemd-detect-virt -q; then
    export SUSEJ_VM=1                    # hyprland.lua: sin blur/sombras
    export WLR_NO_HARDWARE_CURSORS=1
  fi
  start-hyprland -- --i-am-really-stupid > /tmp/hyprland.log 2>&1
  echo "Hyprland terminó. Registro: /tmp/hyprland.log — escribe «start-hyprland -- --i-am-really-stupid» para reintentar."
fi
