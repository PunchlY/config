{den, ...}: {
  den.hosts.x86_64-linux.hass.users.punchly = {};

  den.aspects.hass.includes = [
    (den.batteries.tty-autologin "punchly")
  ];

  den.aspects.hass.nixos = {
    config,
    pkgs,
    ...
  }: {
    boot.kernelPackages = pkgs.linuxPackages_latest;

    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    hardware.bluetooth.enable = true;

    sops.secrets.cloudflared-credentials = {
      format = "json";
      sopsFile = ./cloudflared-credentials.json;
      key = "";
      mode = "0400";
    };

    services.cloudflared = {
      enable = true;
      tunnels."4a871ad8-cf18-431f-95eb-1821dacb2bee" = {
        credentialsFile = config.sops.secrets.cloudflared-credentials.path;
        default = "http_status:404";
        ingress."hass.punchly.eu.org".service = "http://localhost:8123";
      };
    };

    services.logind.settings.Login = {
      HandleLidSwitch = "ignore";
      HandleLidSwitchExternalPower = "ignore";
      HandleLidSwitchDocked = "ignore";
    };
  };
}
