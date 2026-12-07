{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [ ./base.nix ];

  options.roles.desktop.enable = lib.mkEnableOption "full desktop env w/ a bunch of apps I use";

  config = lib.mkIf config.roles.desktop.enable {
    programs.wireshark = {
      enable = true;
      package = pkgs.wireshark;
    };

    environment.systemPackages = with pkgs; [
      firefox
      ghostty
      bitwarden-desktop
      trilium-desktop
      orca-slicer
      qbittorrent
      obs-studio
      vlc
      mpv
      helvum
      yubioath-flutter
      vesktop
    ];
  };
}
