{inputs, ...}: {
  flake-file.inputs = {
    droidloom.url = "github:denialwm/droidloom/nixos";
  };

  den.aspects.services.droidloom.nixos = _: {
    imports = [inputs.droidloom.nixosModules.default];

    programs.droidloom.enable = true;

    security.polkit = {
      enable = true;
      enablePkexecWrapper = true;
    };
  };
}
