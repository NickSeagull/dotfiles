#!/usr/bin/env bash
set -euo pipefail

smoke=${1:-$(dirname "$0")/smoke.sh}
fixtures=$(mktemp -d)
trap 'rm -rf "$fixtures"' EXIT
export PATH="$fixtures:$PATH"
export SMOKE_CASE

cat > "$fixtures/systemctl" <<'MOCK'
#!/usr/bin/env bash
[[ $# == 5 && $1 == --user && $2 == show  && $4 == --value ]] || exit 99
if [[ $3 == --property=LoadState && $5 == xdg-desktop-portal-hyprland.service ]]; then
  case $SMOKE_CASE in
    portal-missing) echo not-found ;;
    portal-unknown) echo 'PRIVATE_DIAGNOSTIC' >&2; exit 1 ;;
    *) echo loaded ;;
  esac
  exit 0
fi
[[ $3 == --property=ActiveState ]] || exit 99
case $SMOKE_CASE:$5 in
  wallpaper-inactive:workstation-wallpaper.service|audio-inactive:wireplumber.service) echo inactive ;;
  polkit-inactive:polkit-gnome.service) echo inactive ;;
  inactive:waybar.service) echo inactive ;;
  unknown:hyprland-session.target) echo 'PRIVATE_DIAGNOSTIC'; echo 'PRIVATE_DIAGNOSTIC' >&2; exit 1 ;;
  unexpected:waybar.service) echo 'PRIVATE_DIAGNOSTIC' ;;
  *) echo active ;;
esac
MOCK
cat > "$fixtures/hyprctl" <<'MOCK'
#!/usr/bin/env bash
[[ $# == 2 && $1 == -j && $2 == configerrors ]] || exit 99
case $SMOKE_CASE in
  empty-line) printf '%s\n' '[""]' ;;
  whitespace-only) printf '%s\n' '["  \n\t"]' ;;
  mixed-errors) printf '%s\n' '["", "  \n\t", "  PRIVATE_DIAGNOSTIC  ", ""]' ;;
  synthetic-error) printf '%s\n' '["PRIVATE_DIAGNOSTIC"]' ;;
  errors) echo '["PRIVATE_DIAGNOSTIC", "PRIVATE_DIAGNOSTIC"]' ;;
  malformed) echo 'PRIVATE_DIAGNOSTIC' ;;
  wrong-shape) echo '[{"PRIVATE_DIAGNOSTIC":0}]' ;;
  multiple-docs) printf '[]\n[]\n' ;;
  ipc-failure) echo '[]'; echo 'PRIVATE_DIAGNOSTIC' >&2; exit 1 ;;
  *) echo '[]' ;;
esac
MOCK
chmod +x "$fixtures/systemctl" "$fixtures/hyprctl"
for command in ghostty fuzzel workstation-{apps,herdr,notifications,session,desktop-help,desktop-smoke}; do
  printf '#!/usr/bin/env bash\nexit 99\n' > "$fixtures/$command"
  chmod +x "$fixtures/$command"
done

expect() {
  local scenario=$1 expected_status=$2 expected_output=$3 actual_status=0 output
  shift 3
  SMOKE_CASE=$scenario output=$(bash -euo pipefail "$smoke" "$@" 2>&1) || actual_status=$?
  if [[ $actual_status != "$expected_status" || $output != *"$expected_output"* || $output == *PRIVATE_DIAGNOSTIC* ]]; then
    printf 'fallo en fixture %s (retorno %s, se esperaba %s)\n' "$scenario" "$actual_status" "$expected_status" >&2
    exit 1
  fi
}

expect ok 0 'configerrors: 0'
expect ok 0 'unidad xdg-desktop-portal-hyprland.service: disponible (bajo demanda)'
expect ok 0 'unidad workstation-wallpaper.service: activa'
expect ok 0 'fondo visible, interacción, apariencia, PAM y captura física: sin verificar'
expect wallpaper-inactive 1 'unidad workstation-wallpaper.service: no activa'
expect portal-missing 1 'unidad xdg-desktop-portal-hyprland.service: no disponible'
expect portal-unknown 2 'unidad xdg-desktop-portal-hyprland.service: sin verificar'
expect audio-inactive 1 'unidad wireplumber.service: no activa'
expect ok 0 'unidad polkit-gnome.service: activa'
expect ok 0 'diálogo de autorización: sin verificar'
expect polkit-inactive 1 'unidad polkit-gnome.service: no activa'
expect inactive 1 'unidad waybar.service: no activa'
expect empty-line 0 'configerrors: 0'
expect whitespace-only 0 'configerrors: 0'
expect mixed-errors 1 'configerrors: 1'
expect synthetic-error 1 'configerrors: 1'
expect errors 1 'configerrors: 2'
expect unknown 2 'unidad hyprland-session.target: sin verificar'
expect unexpected 2 'unidad waybar.service: sin verificar'
expect malformed 2 'configerrors: sin verificar'
expect wrong-shape 2 'configerrors: sin verificar'
expect multiple-docs 2 'configerrors: sin verificar'
expect ipc-failure 2 'configerrors: sin verificar'
expect help 0 'Uso: workstation-desktop-smoke' --help
expect invalid 2 '' --invalid
rm "$fixtures/workstation-apps"
expect missing 1 'ejecutable workstation-apps: ausente'
expect malformed 2 'configerrors: sin verificar'
printf 'smoke: 27 casos comprobados\n'
