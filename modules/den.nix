{
  inputs,
  den,
  ...
}: let
  lock = builtins.fromJSON (builtins.readFile "${inputs.den}/templates/ci/flake.lock");
in {
  imports = [
    inputs.flake-file.flakeModules.dendritic
    inputs.den.flakeModules.dendritic
  ];

  flake-file.inputs = {
    flake-file.url = "github:denful/flake-file";
    den.url = "github:denful/den";

    home-manager.url = "github:nix-community/home-manager";

    # https://github.com/denful/den/issues/808
    gen.url = "github:sini/gen/${lock.nodes.gen.locked.rev}";
    nix-effects.url = "github:denful/nix-effects/${lock.nodes.nix-effects.locked.rev}";
  };

  den.schema.host.includes = [
    (den.lib.policy.mkPolicy "lib-to-host" ({host, ...}:
      den.lib.policy.route {
        fromClass = "lib";
        intoClass = host.class;
        intoPath = ["lib"];
        guard = {options, ...}: options ? lib;
      }))
  ];

  den.schema.user.classes = ["user" "homeManager"];
  den.schema.user.includes = [
    (den.lib.policy.mkPolicy "lib-to-hm" (_:
      den.lib.policy.route {
        fromClass = "lib";
        intoClass = "homeManager";
        intoPath = ["lib"];
        guard = {options, ...}: options ? lib;
      }))
  ];

  den.default.includes = [
    den.batteries.hostname
    den.batteries.define-user
    den.batteries.mutual-provider
    den.batteries.host-aspects
    # den.batteries.user-aspects
    den.batteries.inputs'
    den.batteries.self'
  ];

  den.default.nixos = _: {
    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "backup";
    };

    environment.pathsToLink = [
      "/share/applications"
      "/share/xdg-desktop-portal"
    ];

    system.stateVersion = "26.11";
  };

  den.default.homeManager = _: {
    home.stateVersion = "26.11";
  };
}
