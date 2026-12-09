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

    pinentry.package =
      if (osConfig.networking.hostName == "jemos") then
        (pkgs.writeShellScriptBin "pinentry-wsl" ''
          exec "/mnt/c/Program Files/Gpg4win/bin/pinentry.exe" "$@"
        '')
      else if osConfig.roles.desktop.enable then
        pkgs.pinentry-qt
      else
        pkgs.pinentry-tty;

    extraConfig = ''
      allow-loopback-pinentry
      no-grab
    '';
  };

  programs.gpg = {
    enable = true;

    settings = {
      default-key = "F64B0BA9E39DBED521192424DB94FE4BC4CC9852";
    };

    scdaemonSettings = {
      pcsc-shared = true;
      disable-ccid = true;
    };
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableBashIntegration = true;
    silent = true;
  };

  home.stateVersion = "26.11";
}
