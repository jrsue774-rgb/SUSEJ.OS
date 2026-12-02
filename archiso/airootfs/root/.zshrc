# SUSEJ — al abrir kitty se muestra fastfetch con el logo de SUSEJ.
# Solo en kitty (KITTY_WINDOW_ID); no en la TTY ni en shells anidadas dentro de la misma ventana.
if [[ -o interactive && -n "$KITTY_WINDOW_ID" && -z "$SUSEJ_FASTFETCH_SHOWN" ]] && command -v fastfetch >/dev/null 2>&1; then
    export SUSEJ_FASTFETCH_SHOWN=1
    fastfetch
fi
