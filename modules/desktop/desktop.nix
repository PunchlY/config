{den, ...}: {
  den.aspects.desktop.includes = [
    den.aspects.plymouth
    den.aspects.desktop.niri
    (den.lib.policy.mkPolicy "default-desktop-session" (_:
      den.lib.policy.resolve {
        desktop = "niri-uwsm";
      }))
  ];
}
