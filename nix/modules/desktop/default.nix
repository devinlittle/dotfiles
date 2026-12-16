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
    programs.virt-manager = {
      enable = true;
      package = pkgs.virt-manager;
    };

    environment.systemPackages = with pkgs; [
      firefox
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
      virt-viewer

      #     kdePackages.krdp
      #     kdePackages.ark
      #     kdePackages.dolphin
      #     kdePackages.kate
      #     kdePackages.gwenview
    ];

  };
}
