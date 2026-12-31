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
    environment.systemPackages = with pkgs; [
      ghostty
      ttyd

      clang
      llvm
      lld
      lldb
      gnumake
      #      compiler-rt
      mold
      ccache
      cmake
      meson
      ninja
      just
      gperf
      patchelf
      openssl
      openssl.out
      openssl.dev
      ncurses

      pkg-config
      ncurses.dev
      openssl.dev
      elfutils
      elfutils.dev
      flex
      bison
      bc
      perl
      python3
      cpio
      pahole

      fluxcd
      kustomize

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

    programs.nix-ld = {
      enable = true;
      libraries = with pkgs; [
        stdenv.cc.cc
        zlib
        fuse3
        icu
        nss
        openssl
        curl
        expat
        ncurses
        elfutils
      ];
    };

    environment.pathsToLink = [
      "/include"
      "/lib/pkgconfig"
    ];

    environment.variables = {
      PKG_CONFIG_PATH = "/run/current-system/sw/lib/pkgconfig";
      CPATH = "/run/current-system/sw/include";
      LIBRARY_PATH = "/run/current-system/sw/lib";
      NIX_LDFLAGS = "-rpath /run/current-system/sw/lib";
    };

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

    services.pcscd = {
      enable = true;
      plugins = [ pkgs.ccid ];
    };

    services.udev.enable = true;

    services.udev.packages = with pkgs; [
      libu2f-host
      yubikey-personalization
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

    virtualisation.spiceUSBRedirection.enable = true;
  };
}
