{den, ...}: {
  den.schema.host.users.owner.userName = "punchly";

  den.aspects.owner.includes = [
    den.batteries.primary-user
    ({user}: den.aspects.${user.userName} or {})
  ];

  den.aspects.owner.user = _: {
    uid = 1000;
    extraGroups = [
      "audio"
      "video"
      "input"
    ];
  };

  den.aspects.punchly.user = _: {
    description = "PunchlY";

    initialHashedPassword = "$y$j9T$K/hxRPyR.lSbYJwU1kbEI.$Uk.bhCt/rESx.qWrrUhUKKJMitZpWjqJpA0.URGoKXB";

    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDMvu8NSsF7TP9JxxPhHeij113Kmw61KSPfpbLQvpsoY punchly@nano"
    ];
  };

  den.aspects.punchly.homeManager = _: {
    programs.git = {
      settings.user = {
        name = "PunchlY";
        email = "punchly9lin@gmail.com";
      };
    };
  };
}
