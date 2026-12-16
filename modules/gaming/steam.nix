{
  inputs,
  den,
  lib,
  ...
}: {
  flake-file.inputs = {
    steam-config-nix.url = "github:different-name/steam-config-nix";
  };

  den.aspects.gaming.steam.includes = [
    (den.lib.policy.mkPolicy "steam-config-to-hm" ({user, ...}:
      lib.optional (builtins.elem "homeManager" user.classes) (
        den.lib.policy.route {
          fromClass = "steamConfig";
          intoClass = "homeManager";
          intoPath = ["programs" "steam" "config"];
          guard = {options, ...}: options ? programs.steam.config;
        }
      )))
  ];

  den.aspects.gaming.steam.nixos = _: {
    imports = [inputs.chaotic.vendored.jovian.nixosModules.default];

    jovian.steam.enable = true;
  };

  den.aspects.gaming.steam.homeManager = {lib, ...}: {
    imports = [inputs.steam-config-nix.homeModules.default];

    programs.steam.config.enable = true;

    xdg.dataFile = {
      "Steam/config/htmlcache/External Extensions/kdbmhfkmnlmbkgbabkdealhhbfhlmmon.json".text = lib.toJSON {
        external_update_url = "https://clients2.google.com/service/update2/crx";
      };
    };
  };

  den.aspects.gaming.steamos.includes = [
    den.aspects.gaming.steam
    den.aspects.plymouth
    (den.lib.policy.mkPolicy "steamos-user" ({user, ...}:
      lib.optional user.owner (
        den.lib.policy.provide {
          class = "nixos";
          module = _: {
            jovian.steam.user = user.userName;
          };
        }
      )))
    (den.lib.policy.mkPolicy "steamos-desktop" ({desktop, ...}:
      den.lib.policy.provide {
        class = "nixos";
        module = _: {
          jovian.steam.desktopSession = desktop;
        };
      }))
  ];

  den.aspects.gaming.steamos.nixos = {lib, ...}: {
    jovian.steam = {
      autoStart = true;
      desktopSession = lib.mkDefault "gamescope-wayland";
      environment.PROTON_USE_RAW_INPUT = "1";
    };
  };

  den.aspects.gaming.steamos.homeManager = {...}: {
    xdg.desktopEntries.switch-to-game-mode = {
      name = "Game Mode";
      genericName = "Game Mode";
      exec = "steamosctl switch-to-game-mode";
    };
  };

  den.aspects.gaming.steamos.decky.includes = [
    (den.lib.policy.mkPolicy "decky-user" ({user, ...}:
      lib.optionals user.owner [
        (den.lib.policy.provide {
          class = "nixos";
          module = _: {
            jovian.decky-loader = {
              user = user.userName;
            };
          };
        })
        (den.lib.policy.provide {
          class = "homeManager";
          module = _: {
            xdg.dataFile."Steam/.cef-enable-remote-debugging".text = "";
          };
        })
      ]))
  ];

  den.aspects.gaming.steamos.decky.nixos = _: {
    jovian.decky-loader.enable = true;
  };
}
