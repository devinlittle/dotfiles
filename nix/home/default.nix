{
  lib,
  config,
  pkgs,
  username,
  osConfig,
  ...
}:
let
  dotfilesDir = "${config.home.homeDirectory}/dotfiles";
  configDir = "${dotfilesDir}/.config";
  configEntries = builtins.attrNames (builtins.readDir ../../.config);

  link = path: config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/${path}";
in
{
  home.username = username;
  home.homeDirectory = "/home/${username}";

  home.packages = with pkgs; [
    nodejs
    cargo
    python3
    go
    unzip
  ];

  xdg.configFile = lib.genAttrs configEntries (name: {
    source = link ".config/${name}";
  });

  home.file = {
    ".bashrc".source = link ".bashrc";
    ".profile".text = ''
      if [ -n "$BASH_VERSION" ]; then
        if [ -f "$HOME/.bashrc" ]; then
          . "$HOME/.bashrc"
        fi
      fi
    '';
    ".gitconfig".source = link ".gitconfig";
    ".ssh".source = link ".ssh";

    ".gnupg/gpg.conf".source = link ".gnupg/gpg.conf";
    ".gnupg/scdaemon.conf".source = link ".gnupg/scdaemon.conf";
  };

  services.gpg-agent = {
    enable = true;
    enableSshSupport = true;
    enableExtraSocket = true;

    defaultCacheTtl = 600;
    maxCacheTtl = 7200;
    defaultCacheTtlSsh = 600;
    maxCacheTtlSsh = 7200;

    sshKeys = [
      "E10885AE4651936132613F75D6633478927E5A53"
    ];

    pinentry.package = if osConfig.roles.desktop.enable then pkgs.pinentry-qt else pkgs.pinentry-tty;

    extraConfig = ''
      allow-loopback-pinentry
      no-grab
    '';
  };

  home.stateVersion = "26.11";
}
