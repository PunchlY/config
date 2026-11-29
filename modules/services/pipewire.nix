{
  den.aspects.services.pipewire.nixos = {pkgs, ...}: {
    environment.systemPackages = [pkgs.wiremix];

    services.pulseaudio.enable = false;
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;
    };
  };
}
