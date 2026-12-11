{
  config,
  pkgs,
  lib,
  ...
}:
{
  config = lib.mkIf config.roles.dev.enable {
    virtualisation.docker = {
      rootless = {
        enable = true;
        setSocketVariable = true;

        daemon.settings = {
          features.buildkit = true;
          log-driver = "json-file";
          log-opts = {
            max-size = "10m";
            max-file = "3";
          };
        };

        autoPrune = {
          enable = true;
          dates = "weekly";
          flags = [ "--all" ];
        };
      };
    };
  };
}
