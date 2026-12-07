{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf (config.roles.gaming.enable) {
    environment.systemPackages = [ pkgs.dolphin-emu ];
  };
}
