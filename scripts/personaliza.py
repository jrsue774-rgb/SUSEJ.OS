#!/usr/bin/env python3
"""SUSEJ OS — centro de personalización (versión mínima modular).

Módulos disponibles:
  --wallpaper RUTA   Fija el fondo en la sesión Wayland (swaybg) o X11 (feh).
  --info             Muestra información del sistema.
  --gui              Abre una ventana GTK sencilla (sin dependencias extra).
"""
import argparse
import os
import shutil
import subprocess
import sys

# Colores de la marca SUSEJ OS
ACCENT = "#00E5FF"
SECONDARY = "#3B82F6"
BG = "#0B0F19"
SURFACE = "#131927"


def detectar_sesion():
    """Devuelve 'wayland' o 'x11' según las variables de entorno."""
    if os.environ.get("WAYLAND_DISPLAY"):
        return "wayland"
    if os.environ.get("DISPLAY"):
        return "x11"
    return "desconocida"


def cmd_wallpaper(args):
    ruta = os.path.abspath(os.path.expanduser(args.wallpaper))
    if not os.path.isfile(ruta):
        print(f"ERROR: no existe la imagen: {ruta}", file=sys.stderr)
        return 1
    sesion = detectar_sesion()
    if sesion == "wayland":
        if not shutil.which("swaybg"):
            print("ERROR: falta swaybg", file=sys.stderr)
            return 1
        # --background mantiene el proceso en primer plano; se lanza en segundo plano.
        subprocess.Popen(["swaybg", "-i", ruta, "-m", "fill"],
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        print(f"Fondo aplicado (Wayland): {ruta}")
    elif sesion == "x11":
        if not shutil.which("feh"):
            print("ERROR: falta feh", file=sys.stderr)
            return 1
        subprocess.run(["feh", "--bg-fill", ruta], check=True)
        print(f"Fondo aplicado (X11): {ruta}")
    else:
        print(f"ERROR: sesión gráfica {sesion}; no se puede aplicar el fondo", file=sys.stderr)
        return 1
    return 0


def cmd_info(args):
    print("SUSEJ OS — información del sistema")
    print(f"  Sesión gráfica : {detectar_sesion()}")
    with open("/etc/os-release", encoding="utf-8") as f:
        for linea in f:
            if linea.startswith("PRETTY_NAME="):
                print("  Base           :", linea.split("=", 1)[1].strip().strip('"'))
                break
    print(f"  Acento         : {ACCENT}")
    print(f"  Secundario     : {SECONDARY}")
    print(f"  Fondo          : {BG}")
    print(f"  Superficie     : {SURFACE}")
    return 0


def cmd_gui(args):
    try:
        import gi
        gi.require_version("Gtk", "3.0")
        from gi.repository import Gtk
    except (ImportError, ValueError) as exc:
        print(f"ERROR: GTK3 no disponible: {exc}", file=sys.stderr)
        return 1

    win = Gtk.Window(title="SUSEJ OS — Personalización")
    win.set_default_size(420, 240)
    win.modify_bg(Gtk.StateType.NORMAL, __import__("gi").repository.Gdk.Color.parse(BG)[1])
    box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10)
    box.set_border_width(20)
    win.add(box)

    titulo = Gtk.Label(label="<b>SUSEJ OS</b>\nLigero, tuyo y sin límites")
    titulo.set_use_markup(True)
    box.pack_start(titulo, False, False, 0)

    sesion = Gtk.Label(label=f"Sesión detectada: {detectar_sesion()}")
    box.pack_start(sesion, False, False, 0)

    btn = Gtk.Button(label="Ver información del sistema")
    btn.connect("clicked", lambda _b: cmd_info(args))
    box.pack_start(btn, False, False, 0)

    win.connect("destroy", Gtk.main_quit)
    win.show_all()
    Gtk.main()
    return 0


def main():
    p = argparse.ArgumentParser(description="Centro de personalización de SUSEJ OS")
    g = p.add_mutually_exclusive_group(required=True)
    g.add_argument("--wallpaper", metavar="RUTA", help="Ruta de la imagen de fondo")
    g.add_argument("--info", action="store_true", help="Información del sistema")
    g.add_argument("--gui", action="store_true", help="Interfaz GTK")
    args = p.parse_args()
    if args.wallpaper:
        return cmd_wallpaper(args)
    if args.info:
        return cmd_info(args)
    return cmd_gui(args)


if __name__ == "__main__":
    sys.exit(main())
