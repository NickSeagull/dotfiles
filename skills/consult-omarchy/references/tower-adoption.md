# Adopción de uttunul sin interrumpir GNOME

Este procedimiento es para el operador autorizado de la torre. Migra la instalación existente a `nixosConfigurations.uttunul` con Home Manager integrado; no reinstala ni autoriza logout, reboot, suspensión ni cerrar aplicaciones. Como en [`omarchy-update-restart`](https://github.com/omacom/omarchy/blob/c0019dd90e87288d03c06e165ed56c061c698fa7/bin/omarchy-update-restart), una acción de servicio no equivale a reiniciar la máquina y las interrupciones no autorizadas se dejan pendientes. Aquí se usa la activación nativa de NixOS, no el actualizador de Omarchy.

## 1. Preparar recuperación y acceso

- Desde la torre, anotar privadamente la generación activa, la generación del perfil de sistema y el sistema arrancado (`/run/current-system`, `/nix/var/nix/profiles/system`, `/run/booted-system`). Conservar los tres y las generaciones de Home Manager. Confirmar un acceso independiente del SSH y de la red que podrían cambiar, y una conexión SSH **nueva** por la LAN permitida antes de partir. Mantener el acceso existente durante el cambio.
- Revisar que el candidato conserva raíz, EFI y swap reales, kernel y árbol de módulos, arranque systemd-boot, nouveau y firmware; confirmar que no hay remount disruptivo. Revisar el impacto del hostname en DHCP/DNS y en cómo se encuentra la torre; si compromete el acceso, parar antes de activar y conservar temporalmente el hostname anterior mediante un candidato revisado.
- Preservar NetworkManager, SSH sin TCP/22 global, `PasswordAuthentication=true`, `PermitRootLogin=no` y el alcance exacto de la regla LAN. No introducir Tailscale. El operador prepara el dato ACL acordado por el módulo de acceso, fuera del repo, de `/etc/nixos` y del store, con directorio protegido y archivo regular de root `0600`. Verificar privadamente la equivalencia con la ACL en uso y validar la regla efectiva del candidato con su mecanismo de validación **antes** de aplicar el firewall. No volcar reglas, direcciones ni contenido del archivo en logs compartidos. Si falta el dato, no es válido o su carga puede fallar después de desactivar la regla vigente, no activar.
- Guardar privadamente un respaldo limitado de `/etc/nixos` y los enlaces/archivos de usuario gestionados que cambian de propietario (incluido el enlace del perfil). Comprobar que puede recuperarse sin copiar credenciales al checkout ni al store. No pasar el árbol anterior a Nix como fuente del build. Dentro de la operación ya autorizada, justo antes del switch y tras aprobar los demás gates, mover el directorio real `/etc/nixos` a la ubicación de recuperación privada; el activador no debe sobrescribir un directorio con contenido. Agrupar traslado y switch en un programa revisado e inmutable para el candidato exacto, sin incluir datos privados en su fuente. Así una cancelación anterior a la ejecución deja `/etc/nixos` intacto. El candidato coloca un enlace gestionado a la fuente completa, no un flake shim. Si la ejecución falla antes de crear el enlace, comprobar el estado real y restaurar el directorio si el nombre sigue libre; no sobrescribir a ciegas un destino que ya exista.

## 2. Construir y revisar el candidato exacto

Usar la vista Git del checkout: añadir al índice los archivos nuevos ya revisados para que Nix los vea, sin incluir estado privado. La referencia CLI `.#...` filtra por Git; `path:/checkout` o `builtins.getFlake (toString checkout)` pueden copiar también archivos ignorados al store. En expresiones, usar una referencia `git+file:` o una fuente inmutable cuyo inventario se haya verificado. Una instantánea fuera de Git debe contener solo los archivos públicos revisados, nunca `.git`, `.agents-state`, credenciales ni cachés.

Como `nick`, en el checkout revisado y en la torre (no ejecutar binarios Linux desde Mac):

```sh
nix --extra-experimental-features 'nix-command flakes' build --no-write-lock-file --max-jobs 2 --cores 2 \
  --out-link result-uttunul .#nixosConfigurations.uttunul.config.system.build.toplevel
candidate=$(readlink -e result-uttunul)
active=$(readlink -e /run/current-system)
python3 skills/consult-omarchy/scripts/tower-preflight.py "$active" "$candidate"
```

Mantener `result-uttunul` hasta terminar la verificación. Si Python no está disponible en el perfil, usar un intérprete del pin fijado, no instalar paquetes globales para el chequeo. El preflight solo lee ambas salidas: compara identidades de kernel/módulos y unidades, drop-ins y configuración SSH seleccionados. Reporta solo nombres fijos y estados, con `1` si encuentra un cambio o una entrada crítica no legible. No tiene bypass ni distingue por sí solo un cambio intencional de uno accidental: registrar cada diferencia y su resolución para este par exacto de cierres, y rehacer el build/preflight si hay que corregirlo. Un cambio de kernel o módulos no se resuelve simplemente posponiendo el reboot: durante esta adopción se preservan ambos. Comprobar también contra `/run/booted-system`.

El preflight no analiza todas las dependencias, montajes, reglas activas, drop-ins locales/runtime ni la sesión. En la torre, inspeccionar privadamente configuración y dependencias efectivas, política de reinicio/carga de unidades y resultado de `dry-activate`. Si GDM, SSH, NetworkManager o firewall van a parar o reiniciar, no tratar eso como una recarga inocua: corregir el candidato o resolver la interrupción antes de seguir, preservando la sesión y la vía de recuperación. Para GDM, `restartIfChanged=false` protege un caso de cambio de unidad pero no garantiza por sí solo que un cambio de dependencia o activación indirecta no la detenga. Anotar solo estados sanitizados de esas comprobaciones.

El `dry-activate` de este pin termina antes de recorrer los gestores de usuario. Comparar además unidades y drop-ins efectivos de portales, PipeWire y servicios de sesión, incluida su procedencia: retirar una unidad del home puede dejar expuesta otra de `/etc/systemd/user` y provocar un reinicio por cambio de propietario. Revisar también el activador Home Manager. Ejecutar su versión exacta de `sd-switch --dry-run` con `--old-units` y `--new-units` apuntando a los directorios `home-files/.config/systemd/user` de las dos generaciones. Comprobar las acciones resultantes, no solo el ámbito `WantedBy`. Si hay solicitudes o sesiones de portal activas, no reiniciar sus procesos para recoger configuración. No enumerar títulos, contenido de ventanas ni identificadores privados en la evidencia compartida.

## 3. Autorizar y activar con Polkit

El [nixos-rebuild fijado](https://github.com/NixOS/nixpkgs/blob/dd3cfcafd3168dacca0c76edcb40f60247041ade/pkgs/by-name/ni/nixos-rebuild-ng/nixos-rebuild.8.scd) admite `--store-path`: no vuelve a evaluar ni hacer build. Su `switch` actualiza el perfil de sistema y llama a `bin/switch-to-configuration switch` del cierre exacto; el activador actualiza la entrada de arranque, **no** reinicia la máquina. No ejecutar el activador directamente omitiendo el paso de perfil. El wrapper del NixOS fijado usa `systemd-run` para el activador. La operación privilegiada debe ejecutarse en el gestor de sistema y autenticarse con Polkit, sin `--no-ask-password` ni permisos permanentes. Desde SSH puede faltar un agente para la sesión remota aunque GNOME tenga uno. En ese caso, una unidad transitoria del gestor de usuario existente puede lanzar la petición al gestor de sistema: el primer `--user` solo sitúa al cliente de autorización en el contexto gráfico; la unidad interior sigue siendo de sistema y exige la autorización nativa. No iniciar otra sesión ni cambiar reglas Polkit. Avisar antes de solicitar el diálogo de GNOME.

Elegir un sufijo `operation` nuevo y propio de la operación (letras, números y guiones) para identificar las dos unidades transitorias. Si una unidad del intento anterior sigue retenida o en estado `failed`, inspeccionar su estado y journal antes de continuar; no resetear servicios ajenos. El wrapper de `nixos-rebuild` fija las herramientas Nix, pero también busca `systemd-run` por nombre: dar a la unidad un `PATH` explícito del sistema activo revisado, no el de SSH ni el perfil de usuario.

Primero, simulación autorizada desde un contexto con agente Polkit disponible (`adopcion-01` es un ejemplo de sufijo):

```sh
operation=adopcion-01
"$active/sw/bin/systemd-run" --user --wait --pipe --collect --service-type=exec \
  --unit="dotfiles-tower-$operation-authorize-dry" \
  "$active/sw/bin/systemd-run" --wait --pipe --collect --service-type=exec \
  --setenv="PATH=$active/sw/bin" --unit="dotfiles-tower-$operation-dry" \
  -- "$candidate/sw/bin/nixos-rebuild" dry-activate --store-path "$candidate"
```

Revisar privadamente el journal de la unidad y, si el wrapper lo registra por separado, de `nixos-rebuild-switch-to-configuration.service`. El dry-run puede ser incompleto y ejecutar hooks específicos de `dry-activate`; revisar los hooks del candidato y la salida, no inferir éxito por el código de salida solo. No sustituirlo por `test`, que **sí activa** servicios. Si falta autorización, el agente no está disponible, se cancela o hay un resultado inesperado, detenerse sin cambiar la política de privilegios.

Confirmar de nuevo que `/run/current-system` y el candidato coinciden con el par revisado, que la ACL privada sigue válida y que GNOME y el acceso de recuperación están intactos. En la primera adopción, usar el mismo envoltorio de autorización para ejecutar el programa inmutable revisado que agrupa el traslado de `/etc/nixos` y el switch. No trasladar el directorio en una operación separada antes de solicitar autorización. El programa comprueba sus precondiciones y ejecuta, con el candidato fijado en su fuente:

```sh
"$candidate/sw/bin/nixos-rebuild" switch --store-path "$candidate"
```

Conservar el programa y sus comprobaciones como evidencia privada de la operación; no convertirlo en una regla de elevación permanente. En actualizaciones posteriores, si `/etc/nixos` ya es el enlace gestionado esperado, no repetir la adopción ni el traslado.

No añadir flags que omitan comprobaciones ni `--install-bootloader`. Si falla, inspeccionar `/run/current-system`, el perfil y las unidades: pueden no coincidir porque el perfil se cambia antes de activar. Mantener recuperación disponible, no reintentar a ciegas ni hacer rollback automático. Una reparación o recuperación mediante otra activación requiere revisión del candidato, la misma comprobación de impacto y la ruta autorizada.

## 4. Verificar sin iniciar otra sesión

- `/run/current-system` **y** el perfil de sistema resuelven al candidato. `/etc/nixos` resuelve al árbol completo gestionado por ese cierre, y el dato privado de la ACL continúa fuera de él. Kernel, montajes y sesión GNOME preservados; comprobar las aplicaciones abiertas sin enumerar títulos ni capturar pantalla.
- Comprobar el resultado de `home-manager-nick.service` con `systemctl show -p Result -p ExecMainStatus home-manager-nick.service` y su journal para esta activación. Con `useGlobalPkgs=true` y `useUserPackages=false`, el servicio integrado usa los paquetes del sistema para evaluar Home Manager y el activador integrado reemplaza `home-manager-path` en el perfil de `nick`, en lugar de migrar las aplicaciones a `/etc/profiles/per-user`. Verificar como `nick` la lista del perfil (`nix-env -q` para perfil legado, `nix profile list` para perfil moderno), un solo `home-manager-path`, enlaces gestionados al cierre esperado y aplicaciones visibles desde GNOME. Comparar ese paquete y los enlaces con `home-path` y `home-files` de la generación usada por `home-manager-nick`. El enlace de perfil llamado `home-manager` puede conservar la última generación standalone con el driver integrado; no es la autoridad para identificar la generación integrada activa. No ejecutar otro switch standalone, eliminar generaciones, ni cerrar GNOME para forzar redescubrimiento.
- Comprobar GDM, NetworkManager, nftables y SSH activos y abrir una conexión SSH independiente por la vía permitida, sin reutilizar multiplexación. Verificar `PasswordAuthentication` y `PermitRootLogin` efectivos y que la ACL real no se expandió. Solo dar por conservado el acceso después de esa conexión nueva.
- Verificar que la entrada de Hyprland está registrada y su configuración pasa la validación nativa que no arranca una sesión; comprobar que no se lanzaron compositor, barra ni servicios exclusivos de Hyprland sobre GNOME. Diferenciar escritorio instalado de compositor en uso. Dejar cualquier prueba física que requiera otro login pendiente; no declarar captura o sesión física de Hyprland.
- Registrar por separado candidato construido, resultado de activación, generación activa y comprobaciones runtime. Ni build ni `dry-activate` constituyen despliegue.
