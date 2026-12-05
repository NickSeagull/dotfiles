# Desde la raíz integrada: nix eval --offline --impure --raw --expr '
#   import ./config/desktop-validation/test-check.nix { root = ./.; }'
# Para ARM, pasar además `arm = <config HM evaluada del host de laboratorio>`.
# Con ARM, las regresiones se prueban en ARM y el perfil de la torre se evalúa
# como control secundario. Ninguna de las dos evaluaciones activa un perfil.
{
  root ? ../..,
  flake ? builtins.getFlake (toString root),
  pkgs ? flake.darwinConfigurations.djynxx.pkgs,
  arm ? null,
  tower ? flake.nixosConfigurations.uttunul.config.home-manager.users.nick,
  mac ? flake.darwinConfigurations.djynxx.config.home-manager.users.nick,
  macHomeManager ? flake.inputs.home-manager.outPath,
}:
let
  macWithValidation =
    (import (macHomeManager + "/modules") {
      inherit pkgs;
      configuration = {
        imports = [ ./default.nix ];
        home = {
          username = "fixture";
          homeDirectory = "/Users/fixture";
          stateVersion = "26.05";
        };
      };
    }).config;
  desktop = if arm == null then tower else arm;
  check =
    args:
    (import ./check.nix (
      {
        inherit pkgs mac;
        tower = desktop;
      }
      // args
    )).drvPath;
  rejects =
    name: args:
    if !(builtins.tryEval (check args)).success then
      true
    else
      throw "desktop-validation: regresión aceptada: ${name}";
  idle = desktop.services.hypridle;
  units = desktop.systemd.user;
  unit = units.services.hypridle;
  withUnits =
    services:
    desktop
    // {
      systemd = desktop.systemd // {
        user = units // {
          inherit services;
        };
      };
    };
  wallpaper = units.services.workstation-wallpaper;
  desktopFiles = desktop.home.file;
  herdrTarget = pkgs.lib.removePrefix "${desktop.home.homeDirectory}/" "${desktop.xdg.dataHome}/applications/workstation-herdr.desktop";
  unforced = builtins.mapAttrs (
    _: file: if file.target == herdrTarget then file // { force = false; } else file
  ) desktopFiles;
in
assert rejects "autobloqueo" {
  tower = desktop // {
    services = desktop.services // {
      hypridle = idle // {
        settings = idle.settings // {
          general = (idle.settings.general or { }) // {
            lock_cmd = "hyprlock";
          };
        };
      };
    };
  };
};
assert rejects "target gráfico genérico" {
  tower = desktop // {
    systemd = desktop.systemd // {
      user = units // {
        services = units.services // {
          hypridle = unit // {
            Install = unit.Install // {
              WantedBy = [ "graphical-session.target" ];
            };
          };
        };
      };
    };
  };
};
assert rejects "fondo fuera del target Hyprland" {
  tower = withUnits (
    units.services
    // {
      workstation-wallpaper = wallpaper // {
        Install.WantedBy = [ "graphical-session.target" ];
      };
    }
  );
};
assert rejects "segundo propietario del fondo con nombre distinto" {
  tower = withUnits (
    units.services
    // {
      otro-fondo = { inherit (wallpaper) Service Unit Install; };
    }
  );
};
assert rejects "renderer anterior activado" {
  tower = desktop // {
    services = desktop.services // {
      hyprpaper.enable = true;
    };
  };
};
assert rejects "agente anterior activado" {
  tower = desktop // {
    services = desktop.services // {
      hyprpolkitagent.enable = true;
    };
  };
};
assert rejects "unidad hyprpolkitagent duplicada" {
  tower = withUnits (
    units.services
    // {
      hyprpolkitagent = units.services.polkit-gnome;
    }
  );
};
assert rejects "agente de autorización fuera del target Hyprland" {
  tower = withUnits (
    units.services
    // {
      polkit-gnome = units.services.polkit-gnome // {
        Install.WantedBy = [ "graphical-session.target" ];
      };
    }
  );
};
assert rejects "configuración Hyprland no forzada" {
  tower = desktop // {
    xdg = desktop.xdg // {
      configFile = desktop.xdg.configFile // {
        "hypr/hyprland.lua" = desktop.xdg.configFile."hypr/hyprland.lua" // {
          force = false;
        };
      };
    };
  };
};
assert rejects "entrada .desktop no forzada" {
  tower = desktop // {
    home = desktop.home // {
      file = unforced;
    };
  };
};
assert rejects "Waybar en el Mac" {
  mac = mac // {
    home = mac.home // {
      packages = mac.home.packages ++ [ (pkgs.writeShellScriptBin "waybar" "true") ];
    };
  };
};
assert
  !(builtins.any (
    package:
    pkgs.lib.getName package == "workstation-desktop-smoke" || pkgs.lib.getName package == "systemd"
  ) macWithValidation.home.packages);
builtins.seq (check { }) (
  if arm == null then
    "desktop-validation: torre positiva, once regresiones rechazadas e importación Mac sin smoke ni systemd"
  else
    builtins.seq (check { inherit tower; })
      "desktop-validation: ARM y torre positivos, once regresiones ARM rechazadas e importación Mac sin smoke ni systemd"
)
