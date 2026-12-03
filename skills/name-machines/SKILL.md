---
name: name-machines
description: Consultar los nombres de lémures de la CCRU al nombrar equipos, identificar sus asignaciones o planificar un cambio de hostname en estos dotfiles.
---

# Nombrar equipos

1. Consulta las asignaciones y el [catálogo de lémures](references/lemurs.md). Distingue un nombre acordado de uno ya activado en el equipo.
2. Para un equipo nuevo, propone nombres documentados y libres. Separa los atributos de la fuente de tu interpretación sobre el equipo. Confirma la asignación con el usuario antes de registrarla.
3. Usa un nombre distinto por equipo, en minúsculas y sin sufijos de plataforma. Conserva la grafía documentada; cuando haya variantes, acuerda una forma compatible con hostname. Comprueba colisiones en la red y en Tailscale antes de activar.
4. Al acordar una asignación, actualiza el registro de esta skill. Una elección de nombre no autoriza una migración ni determina colores, fondos, aplicaciones o funciones del equipo.

## Asignaciones acordadas

| Equipo | Nombre | Identidad anterior | Estado |
|---|---|---|---|
| MacBook | `djynxx` | `corthan` | Acordado; migración pendiente |
| Torre NixOS | `uttunul` | Sin nombre acordado previo | Acordado; instalación pendiente |

La asociación de Djynxx con movilidad y de Uttunul con profundidad material es una interpretación elegida para estos equipos, no una afirmación de la CCRU sobre ordenadores. Ambos equipos sirven para desarrollo.

## Alcance de una migración

La identidad acordada cubre la salida y el directorio de configuración Nix, el nombre del sistema, el nombre visible en red y Tailscale. Reconciliar las referencias SSH dependientes y las instrucciones operativas, preservando el acceso remoto. Gestionar los valores aplicables mediante NixOS, nix-darwin y Home Manager, según su propietario.

El cambio de nombre no cambia el usuario `nick`, su carpeta personal ni sus claves. Descubrir las dependencias reales antes de activar; conservar los registros históricos como históricos. Actualizar el estado del registro solo después de comprobar el nombre efectivo y el acceso remoto.

## Procedencia del acuerdo

[Elegir nombres de lémures de la CCRU para ambos equipos](https://plane.p.egregore.io/egregore/projects/e4709aa7-c911-4a7b-a9ec-f9eaa2bb905b/issues/8901c8bf-d384-4277-839d-74f047c3b095/) conserva la resolución canónica de esta decisión.
