{
  lib,
  config,
  pkgs,
  username,
  osConfig,
  inputs,
  ...
}:
let
  dotfilesDir = "${config.home.homeDirectory}/dotfiles";
  configEntries = builtins.attrNames (builtins.readDir ../../.config);

  link = path: config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/${path}";
in
{
  home = {
    # this is just "username = username;"
    inherit username;
    homeDirectory = "/home/${username}";

    packages = with pkgs; [
      nodejs
      cargo
      python3
      go
      unzip
      sops
    ];

    file = {
      ".profile".text = ''
        if [ -n "$BASH_VERSION" ]; then
          if [ -f "$HOME/.bashrc" ]; then
            . "$HOME/.bashrc"
          fi
        fi
      '';
    };
  };

  xdg.configFile = lib.genAttrs configEntries (name: {
    source = link ".config/${name}";
  });

  programs = {
    bash = {
      enable = true;

      initExtra = builtins.readFile ../../.bashrc_extra;
    };

    git = {
      enable = true;
      settings = {
        user = {
          name = "Devin Little";
          email = "devinlittlee@gmail.com";
        };
        init.defaultBranch = "master";
        pull.rebase = true;
        push.autoSetupRemote = true;
        core.editor = "nvim";

        user.signingkey = "DB94FE4BC4CC9852";
        commit.gpgsign = true;
        tag.gpgSign = true;
      };
    };

    gpg = {
      enable = true;

      settings = {
        default-key = "F64B0BA9E39DBED521192424DB94FE4BC4CC9852";
      };

      scdaemonSettings = {
        pcsc-shared = true;
        disable-ccid = true;
      };
    };

    ssh = {
      enable = true;
      enableDefaultConfig = false;

      settings = {
        "*" = {
          controlMaster = "auto";
          controlPath = "~/.ssh/master-%r@%n:%p";
          controlPersist = "10m";
          serverAliveInterval = 60;
          serverAliveCountMax = 3;
        };
      };
    };

    lazygit = {
      enable = true;
      enableBashIntegration = true;
      settings = {
        git.overrideGpg = true;
      };
    };

    direnv = {
      enable = true;
      nix-direnv.enable = true;
      enableBashIntegration = true;
      silent = true;
    };

    readline = {
      enable = true;
      variables = {
        completion-ignore-case = true;
        show-all-if-ambiguous = true;
        colored-stats = true;
        mark-symlinked-directories = true;
      };
    };

    zoxide = {
      enable = true;
      enableBashIntegration = true;
      options = [ "--cmd zd" ];
    };

    eza = {
      enable = true;
      enableBashIntegration = true;
    };

    fzf = {
      enable = true;
      enableBashIntegration = true;
    };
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

  imports = [
    inputs.sops-nix.homeManagerModules.sops
  ];

  sops = {
    defaultSopsFile = ../secrets/creds.yaml;
    gnupg.home = "${config.home.homeDirectory}/.gnupg";

    secrets = {
      forgejo_pat = { };
      cpp_user = { };
      cpp_password = { };
    };

    templates = {
      "dev-secrets.env" = {
        path = "${config.home.homeDirectory}/.config/sops-nix/dev-secrets.env";
        content = ''
          export FORGEJO_PAT="${config.sops.placeholder.forgejo_pat}"
        '';
      };
      "netrc" = {
        path = "${config.home.homeDirectory}/.netrc";
        mode = "0600";
        content = ''
          machine rpi.cpp.devinlittle.net
          login ${config.sops.placeholder.cpp_user}
          password ${config.sops.placeholder.cpp_password}
        '';
      };
    };
  };

  home.stateVersion = "26.11";
}
