{
  inputs,
  den,
  lib,
  ...
}: {
  flake-file.inputs = {
    aagl = {
      url = "github:ezKEa/aagl-gtk-on-nix";
      inputs.nixpkgs.autoFollow = false;
      inputs.rust-overlay.autoFollow = false;
      inputs.rust-overlay.inputs.nixpkgs.autoFollow = false;
    };

    steam-config-nix.url = "github:different-name/steam-config-nix";
  };

  flake-file.nixConfig = {
    substituters = ["https://ezkea.cachix.org"];
    trusted-public-keys = ["ezkea.cachix.org-1:ioBmUbJTZIKsHmWWXPe1FSFbeVe+afhfgqgTSNd34eI="];
  };

  den.aspects.gaming.includes = [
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

  den.aspects.gaming.nixpkgs = _: {
    overlays = [
      (den.lib.mkOverlay inputs.aagl)
    ];
  };

  den.aspects.gaming.nixos = {lib, ...}: {
    imports = [
      "${inputs.aagl}/module"
      inputs.chaotic.vendored.jovian.nixosModules.default
    ];

    networking.mihoyo-telemetry.block = true;

    aagl.enableNixpkgsReleaseBranchCheck = false;

    jovian.steam = {
      enable = true;
      autoStart = true;
      desktopSession = lib.mkDefault "gamescope-wayland";
      environment.PROTON_USE_RAW_INPUT = "1";
    };
  };

  den.aspects.gaming.homeManager = {lib, ...}: {
    imports = [inputs.steam-config-nix.homeModules.default];

    programs.steam.config.enable = true;

    xdg.desktopEntries.switch-to-game-mode = {
      name = "Game Mode";
      genericName = "Game Mode";
      exec = "steamosctl switch-to-game-mode";
    };

    xdg.dataFile = {
      "Steam/config/htmlcache/External Extensions/kdbmhfkmnlmbkgbabkdealhhbfhlmmon.json".text = lib.toJSON {
        external_update_url = "https://clients2.google.com/service/update2/crx";
      };
    };
  };
}
