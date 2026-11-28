{
  den.aspects.hass.nixos = {config, ...}: {
    sops.secrets.danmakus = {
      format = "dotenv";
      sopsFile = ./danmakus.env;
      key = "";
    };

    virtualisation.oci-containers.containers.danmakus = {
      image = "ghcr.io/81f9db2ec2/danmakus-core:latest";
      autoStart = true;
      volumes = ["danmakus-data:/app/.danmakus"];
      environmentFiles = [config.sops.secrets.danmakus.path];
      environment = {
        DANMAKUS_CLIENT_ID = "b7a83c55-759c-4757-b1a7-b1035fbfffb2";
      };
    };
  };
}
