{
  den.default.homeManager = {
    config,
    pkgs,
    lib,
    ...
  }: let
    cfg = config.programs.carapace;
    yamlFormat = pkgs.formats.yaml {};
  in {
    options.programs.carapace = {
      specs = lib.mkOption {
        type = lib.types.attrsOf yamlFormat.type;
        default = {};
      };
    };
    config = lib.mkIf cfg.enable {
      xdg.configFile."carapace/specs".source = pkgs.linkFarm "carapace-specs" (
        lib.mapAttrsToList (
          name: spec: {
            name = "${name}.yaml";
            path = yamlFormat.generate "carapace-specs-${name}.yaml" (spec // {inherit name;});
          }
        )
        cfg.specs
      );
    };
  };

  den.aspects.develop.homeManager = {
    config,
    pkgs,
    ...
  }: {
    programs.carapace = {
      enable = true;
      extraPackages = [
        config.programs.zsh.package
        config.programs.fish.package
        config.programs.bash.package
        pkgs.inshellisense
      ];
      environment = {
        CARAPACE_BRIDGES = "zsh,fish,bash,inshellisense";
        CARAPACE_MATCH = 1;
        CARAPACE_EXCLUDES = "nix";
      };
    };
  };
}
