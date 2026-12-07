{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf (config.roles.gaming.enable) {
    environment.systemPackages = with pkgs; [
      zelda64recomp
      sm64coopdx
      dusklight
    ];
  };
}
