#!/usr/bin/env bash
# SUSEJ OS — diagnóstico automático: guarda el error de Hyprland en la compartida.
sleep 15
mkdir -p /media/susej_compartido
modprobe vboxsf 2>/dev/null
mount -t vboxsf susej_compartido /media/susej_compartido 2>/dev/null || exit 0
{
  echo "CMD=$(cat /proc/cmdline)"
  echo "--- .zprofile ---"
  cat /root/.zprofile 2>/dev/null
  echo "--- hyprland.log ---"
  cat /tmp/hyprland.log 2>/dev/null || echo "SIN LOG"
  echo "--- journal ---"
  journalctl -b --no-pager -p warning 2>/dev/null | tail -60
} > /media/susej_compartido/susej-diag.txt 2>&1
sync
exit 0
