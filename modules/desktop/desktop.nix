{
  den,
  lib,
  ...
}: {
  den.aspects.desktop.includes = [
    den.aspects.plymouth
    den.aspects.desktop.niri
    (den.lib.policy.mkPolicy "default-session-id" (_:
      den.lib.policy.resolve {
        desktop = "niri-uwsm";
      }))
    (den.lib.policy.mkPolicy "nixos-default-display-session" ({desktop, ...}:
      den.lib.policy.provide {
        class = "nixos";
        module = _: {
          services.displayManager.defaultSession = lib.mkDefault desktop;
        };
      }))
  ];

  den.aspects.desktop.provides.owner.nixos = {user, ...}: {
    services.displayManager.autoLogin = {
      enable = true;
      user = user.userName;
    };
  };

  den.aspects.desktop.nixos = _: {
    services.displayManager.sddm = {
      enable = true;
      autoLogin.relogin = true;
      wayland.enable = true;
    };
  };

  den.aspects.desktop.homeManager = _: {
    xdg.desktopEntries.poweroff = {
      name = "Poweroff";
      genericName = "Poweroff";
      exec = "systemctl poweroff";
    };

    xdg.desktopEntries.reboot = {
      name = "Reboot";
      genericName = "Reboot";
      exec = "systemctl reboot";
    };

    xdg.desktopEntries.suspend = {
      name = "Sleep";
      genericName = "Sleep";
      exec = "systemctl sleep";
    };
  };
}
