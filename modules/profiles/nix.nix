{
  den.default.nixos = {config, ...}: {
    sops.secrets.github-token = {};

    sops.templates."nix.conf" = {
      content = ''
        access-tokens = github.com=${config.sops.placeholder.github-token}
      '';
      group = "wheel";
      mode = "0440";
    };

    nix.extraOptions = ''
      !include ${config.sops.templates."nix.conf".path}
    '';
  };
}
