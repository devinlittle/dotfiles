{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./retroarch.nix
    ./dolphin.nix
    ./pcsx2.nix
    ./azahar.nix
    ./cemu.nix
    ./eden.nix
    ./prism.nix
    ./native-ports.nix
  ];

  options.roles.gaming.enable = lib.mkEnableOption "gaming and emulators";

  config = {
    lib.mkIf = config.roles.gaming.enable {

      programs.steam = lib.mkIf (pkgs.stdenv.hostPlatform.system == "x86_64-linux") {
        enable = true;
        gamescopeSession.enable = true;
      };

      environment.systemPackages = with pkgs; [
        steam-rom-manager
      ];
    };

    services.syncthing = {
      enable = true;
      user = "devin";
      dataDir = "/home/devin";
    };

    services.sunshine = {
      enable = true;
      autoStart = false;
      capSysAdmin = true;
    };
  };
}
