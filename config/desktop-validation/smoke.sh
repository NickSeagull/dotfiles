usage() {
  cat <<'HELP'
Uso: workstation-desktop-smoke [--help]
Ejecutar localmente en un terminal de Hyprland, como usuario de la sesión.
Usa el PATH del terminal para verificar los comandos del perfil y la
sesión actual para las consultas de solo lectura a systemd e Hyprland.
El backend de portal se comprueba como unidad instalada: puede activarse bajo
demanda. Una unidad activa no confirma que el fondo sea visible ni que
funcione el diálogo de autorización.

0: todos los comandos y servicios esperados disponibles y sin errores de config.
1: falta un comando, hay un servicio no activo o hay errores de config.
2: argumentos inválidos o al menos una consulta no verificable (prevalece sobre 1).

Solo muestra estados y conteos; nunca vuelca diagnósticos. No verifica captura
física, presencia de Kanata fuera del perfil, PAM, apariencia ni interacción.
HELP
}

case $# in
  0) ;;
  1) if [[ $1 == --help ]]; then usage; exit 0; fi; exit 2 ;;
  *) exit 2 ;;
esac

failed=0
unverified=0
for executable in ghostty fuzzel workstation-apps workstation-herdr workstation-notifications \
  workstation-session workstation-desktop-help workstation-desktop-smoke; do
  if type -P "$executable" >/dev/null 2>&1; then
    printf 'ejecutable %s: disponible\n' "$executable"
  else
    printf 'ejecutable %s: ausente\n' "$executable"
    failed=1
  fi
done

# ActiveState comprueba la unidad, independientemente de wrappers y del comm.
probe_unit() {
  local unit=$1 state
  if state=$(timeout 5s systemctl --user show --property=ActiveState --value "$unit" 2>/dev/null); then
    case $state in
      active) printf 'unidad %s: activa\n' "$unit"; return ;;
      inactive|failed|activating|deactivating|reloading|maintenance|refreshing)
        printf 'unidad %s: no activa\n' "$unit"
        failed=1
        return ;;
    esac
  fi
  printf 'unidad %s: sin verificar\n' "$unit"
  unverified=1
}

probe_unit hyprland-session.target
for unit in waybar.service swaync.service polkit-gnome.service hypridle.service \
  workstation-wallpaper.service pipewire.service wireplumber.service xdg-desktop-portal.service; do
  probe_unit "$unit"
done

portal_backend=xdg-desktop-portal-hyprland.service
if load_state=$(timeout 5s systemctl --user show --property=LoadState --value "$portal_backend" 2>/dev/null); then
  case $load_state in
    loaded) printf 'unidad %s: disponible (bajo demanda)\n' "$portal_backend" ;;
    not-found|masked|error|bad-setting)
      printf 'unidad %s: no disponible\n' "$portal_backend"
      failed=1 ;;
    *) printf 'unidad %s: sin verificar\n' "$portal_backend"; unverified=1 ;;
  esac
else
  printf 'unidad %s: sin verificar\n' "$portal_backend"
  unverified=1
fi

# El IPC 0.57.2 puede representar la ausencia de errores como [""].
# Las cadenas del diagnóstico no salen del pipe.
if count=$(timeout 5s hyprctl -j configerrors 2>/dev/null | jq -ers '
    if length == 1 and (.[0] | type == "array" and all(.[]; type == "string"))
    then .[0] | map(select(test("\\S"))) | length
    else error("unexpected configerrors response")
    end' 2>/dev/null); then
  printf 'configerrors: %s\n' "$count"
  if [[ $count != 0 ]]; then failed=1; fi
else
  printf 'configerrors: sin verificar\n'
  unverified=1
fi

printf 'diálogo de autorización: sin verificar\n'
printf 'fondo visible, interacción, apariencia, PAM y captura física: sin verificar\n'
if (( unverified )); then exit 2; fi
exit "$failed"
