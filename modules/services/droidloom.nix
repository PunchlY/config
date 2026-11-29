{
  inputs,
  den,
  lib,
  ...
}: {
  flake-file.inputs = {
    droidloom.url = "github:pharra/droidloom-flake";
  };

  den.aspects.services.droidloom.includes = [
    (den.lib.policy.mkPolicy "droidloom-user" ({user, ...}:
      lib.optional user.owner (
        den.lib.policy.provide {
          class = "nixos";
          module = _: {
            services.droidloom.user = user.userName;
          };
        }
      )))
  ];

  den.aspects.services.droidloom.nixos = _: {
    imports = [inputs.droidloom.nixosModules.default];
    services.droidloom = {
      enable = true;
      manageSubIds = true;
      autoStart = false;
    };
  };
}
