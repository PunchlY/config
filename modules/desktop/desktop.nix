{
  den,
  lib,
  ...
}: {
  den.aspects.desktop.includes = [
    den.aspects.plymouth
    den.aspects.desktop.niri
    (den.lib.policy.mkPolicy "default-desktop-session" (_: [
      (den.lib.policy.resolve {
        desktop = "niri-uwsm";
      })
      (den.lib.policy.provide {
        class = "nixos";
        module = _: {
          services.displayManager.defaultSession = lib.mkDefault "niri-uwsm";
        };
      })
    ]))
    (den.lib.policy.mkPolicy "desktop-user" ({user, ...}:
      lib.optional user.owner (
        den.lib.policy.provide {
          class = "nixos";
          module = _: {
            services.displayManager.autoLogin = {
              enable = true;
              user = user.userName;
            };
          };
        }
      )))
  ];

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
