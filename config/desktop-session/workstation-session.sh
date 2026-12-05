# The Home Manager wrapper supplies the pinned executables and PAM path.
set -euo pipefail
fuzzel=$1 hyprlock=$2 hyprctl=$3 pam=$4
[[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]] || exit 0

pick() {
    local prompt=$1
    shift
    printf '%s\n' "$@" | "$fuzzel" --dmenu --index --only-match --select-index=0 \
        --prompt="$prompt" --lines="$#" --placeholder=
}

choice=$(pick 'Sesión: ' 'Cancelar' 'Bloquear pantalla' 'Cerrar sesión') || exit 0
case $choice in
    1)
        # Do not lock before the NixOS companion has installed authentication.
        if [[ ! -s $pam ]]; then
            pick 'Bloqueo no disponible (falta PAM): ' 'Volver' >/dev/null || true
            exit 0
        fi
        exec "$hyprlock"
        ;;
    2)
        confirm=$(pick 'Se cerrarán las aplicaciones: ' 'Cancelar' 'Sí, cerrar sesión') || exit 0
        if [[ $confirm == 1 ]]; then
            exec "$hyprctl" eval 'hl.dispatch(hl.dsp.exit())'
        fi
        ;;
esac
