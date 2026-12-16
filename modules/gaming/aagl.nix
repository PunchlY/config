{
  inputs,
  den,
  ...
}: {
  flake-file.inputs = {
    aagl = {
      url = "github:ezKEa/aagl-gtk-on-nix";
      inputs.nixpkgs.autoFollow = false;
      inputs.rust-overlay.autoFollow = false;
      inputs.rust-overlay.inputs.nixpkgs.autoFollow = false;
    };
  };

  flake-file.nixConfig = {
    substituters = ["https://ezkea.cachix.org"];
    trusted-public-keys = ["ezkea.cachix.org-1:ioBmUbJTZIKsHmWWXPe1FSFbeVe+afhfgqgTSNd34eI="];
  };

  den.aspects.gaming.aagl.nixpkgs = _: {
    overlays = [
      (den.lib.mkOverlay inputs.aagl)
    ];
  };

  den.aspects.gaming.aagl.nixos = _: {
    imports = ["${inputs.aagl}/module"];

    aagl.enableNixpkgsReleaseBranchCheck = false;
  };
}
