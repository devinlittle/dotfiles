{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf (config.roles.gaming.enable) {
    environment.systemPackages = [ pkgs.pcsx2 ];
  };
}
