{
  lib,
  config,
  pkgs,
  ...
}:
{

  options.roles.dev.enable = lib.mkEnableOption "development enviorment";

  imports = [
    ./cross.nix
    ./docker.nix
  ];

  config = lib.mkIf config.roles.dev.enable {
    services.pcscd = {
      enable = true;
      plugins = [ pkgs.ccid ];
    };
    services.udev.enable = true;

    services.udev.packages = with pkgs; [
      libu2f-host
      yubikey-personalization
    ];

    virtualisation.spiceUSBRedirection.enable = true;

    environment.systemPackages = with pkgs; [
      ghostty
      ttyd

      clang
      llvm
      lld
      lldb
      #      compiler-rt
      mold
      ccache
      cmake
      meson
      ninja
      just
      gperf
      patchelf

      lazygit
      stylua
      shfmt
      shellcheck
      tree-sitter

      bun

      statix
      manix

      picocom
    ];

    security.polkit.enable = true;
    security.polkit.extraConfig = ''
      polkit.addRule(function(action, subject) {
        if ((action.id == "org.debian.pcsc-lite.access_pcsc" ||
             action.id == "org.debian.pcsc-lite.access_card") &&
            subject.isInGroup("wheel")) {
          return polkit.Result.YES;
        }
      });
    '';

    programs.nix-ld.enable = true;
    programs.nix-ld.libraries = with pkgs; [
      stdenv.cc.cc
      zlib
      fuse3
      icu
      nss
      openssl
      curl
      expat
    ];

    fonts.packages = with pkgs; [
      fira
      fira-code
      noto-fonts
      nerd-fonts.fira-code
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
    ];

    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
      enableBashIntegration = true;
      silent = true;
    };

  };
}
