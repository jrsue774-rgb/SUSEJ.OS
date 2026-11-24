# SUSEJ OS — iniciar Hyprland solo en tty1.
# Sin `exec`: si Hyprland falla o sale, queda la consola.
if [[ -z "${WAYLAND_DISPLAY}" && "$(tty)" == "/dev/tty1" ]]; then
  export XDG_SESSION_TYPE=wayland
  export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/0}"
  [[ -d "${XDG_RUNTIME_DIR}" ]] || { mkdir -p "${XDG_RUNTIME_DIR}" && chmod 700 "${XDG_RUNTIME_DIR}"; }
  # VMSVGA sin 3D: un solo renderer coherente (llvmpipe) para Hyprland y Kitty.
  export MESA_LOADER_DRIVER_OVERRIDE=llvmpipe
  export LIBGL_ALWAYS_SOFTWARE=1
  export WLR_RENDERER_ALLOW_SOFTWARE=1
  export WLR_NO_HARDWARE_CURSORS=1
  /usr/bin/Hyprland --i-am-really-stupid 2>&1 | tee /tmp/hyprland.log
fi
