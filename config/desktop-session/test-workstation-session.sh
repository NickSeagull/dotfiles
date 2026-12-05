#!/usr/bin/env bash
set -euo pipefail

session=$(dirname "$0")/workstation-session.sh
fixture=$(mktemp -d)
trap 'rm -rf "$fixture"' EXIT
export fixture

cat > "$fixture/picker" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
[[ $# -eq 7 && $1 == --dmenu && $2 == --index && $3 == --only-match && $4 == --select-index=0 && $7 == --placeholder= ]]
options=$(cat)
printf '%s\n' "$options" >> "$fixture/options"
[[ $6 == "--lines=$(printf '%s\n' "$options" | awk 'END { print NR }')" ]]
case $5 in
    '--prompt=Sesión: ') [[ $6 == --lines=3 ]]; reply=$first ;;
    '--prompt=Se cerrarán las aplicaciones: ') [[ $6 == --lines=2 ]]; reply=$second ;;
    '--prompt=Bloqueo no disponible (falta PAM): ') [[ $6 == --lines=1 ]]; reply=0 ;;
    *) exit 99 ;;
esac
printf '%s\n' "$reply" >> "$fixture/calls"
[[ $reply != escape ]] || exit 1
[[ $reply != failed-with-output ]] || { printf '1\n'; exit 1; }
printf '%s' "$reply"
EOF
cat > "$fixture/action" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "${0##*/}" "$@" >> "$fixture/actions"
EOF
chmod +x "$fixture/picker" "$fixture/action"
cp "$fixture/action" "$fixture/hyprlock"
cp "$fixture/action" "$fixture/hyprctl"
printf '%s\n' 'PAM fixture; not a PAM configuration' > "$fixture/pam"

run() {
    : > "$fixture/options"
    : > "$fixture/calls"
    : > "$fixture/actions"
    first=$1 second=$2 HYPRLAND_INSTANCE_SIGNATURE=${3-fixture} bash "$session" \
        "$fixture/picker" "$fixture/hyprlock" "$fixture/hyprctl" "$fixture/pam"
}

for reject in 0 escape '' -1 9 failed-with-output; do
    run "$reject" 1
    [[ ! -s $fixture/actions && $(wc -l < "$fixture/calls") -eq 1 ]]
    [[ $(cat "$fixture/options") == $'Cancelar\nBloquear pantalla\nCerrar sesión' ]]
    run 2 "$reject"
    [[ ! -s $fixture/actions && $(wc -l < "$fixture/calls") -eq 2 ]]
    [[ $(cat "$fixture/options") == $'Cancelar\nBloquear pantalla\nCerrar sesión\nCancelar\nSí, cerrar sesión' ]]
done

run 2 1 ''
[[ ! -s $fixture/actions && ! -s $fixture/calls ]]
run 2 1
[[ $(cat "$fixture/actions") == $'hyprctl\neval\nhl.dispatch(hl.dsp.exit())' ]]
run 1 1
[[ $(cat "$fixture/actions") == hyprlock ]]
rm "$fixture/pam"
run 1 1
[[ ! -s $fixture/actions && $(wc -l < "$fixture/calls") -eq 2 ]]
printf '%s\n' 'workstation-session: casos simulados correctos'
