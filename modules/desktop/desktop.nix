{den, ...}: {
  den.aspects.desktop.includes = [
    den.aspects.plymouth
    den.aspects.desktop.niri
    (den.lib.policy.mkPolicy "default-desktop-session" (_:
      den.lib.policy.resolve {
        desktop = "niri-uwsm";
      }))
  ];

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
