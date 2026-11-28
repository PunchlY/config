{
  den.aspects.hass.nixos = {config, ...}: {
    fileSystems."/var/lib/jellyfin" = {
      device = "/dev/disk/by-uuid/bae3071b-0460-4e80-8b5f-0ba930fd7ff3";
      fsType = "ext4";
      options = [
        "nofail"
        "x-systemd.device-timeout=15s"
      ];
    };

    virtualisation.oci-containers.containers.jellyfin = {
      image = "docker.io/jellyfin/jellyfin:latest";
      volumes = [
        "/var/lib/jellyfin:/data"
        "/var/lib/jellyfin/config:/config"
        "/var/lib/jellyfin/cache:/cache"
      ];
      extraOptions = ["--network=host"];
    };

    systemd.services."${config.virtualisation.oci-containers.backend}-jellyfin" = {
      wantedBy = ["multi-user.target"];
      bindsTo = ["var-lib-jellyfin.mount"];
      after = ["var-lib-jellyfin.mount"];
      unitConfig = {
        RequiresMountsFor = ["/var/lib/jellyfin"];
      };
    };

    networking.firewall = {
      allowedTCPPorts = [
        8096
      ];
      allowedUDPPorts = [
        7359
        1900
      ];
    };
  };
}
