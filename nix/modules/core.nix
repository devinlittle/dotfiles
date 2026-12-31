{
  lib,
  config,
  pkgs,
  ...
}:
{
  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";

  networking.hostName = lib.mkDefault "";
  networking.dhcpcd.enable = lib.mkDefault true;
  networking.firewall.enable = false;
  networking.networkmanager.enable = lib.mkDefault true;

  users.mutableUsers = lib.mkDefault true;
  users.users.devin = {
    isNormalUser = true;
    initialPassword = "init_pass";
    extraGroups = [
      "wheel"
      "systemd-journal"
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAd9VYvW87VL9rQpJBH+nETFHYKFt/tkcsO48N6vasNS openpgp:0xC4CC9852"
    ];
  };

  services.openssh = {
    enable = true;
    ports = [ 22 ];
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "prohibit-password";
      AllowAgentForwarding = true;
      StreamLocalBindUnlink = "yes";
    };
  };

  environment.systemPackages = with pkgs; [
    git
    eza
    fd
    ripgrep
    fzf
    tree
    jq
    pv
    ncdu
    fastfetch
    onefetch
    cmatrix
    file
    dix
    nh

    neovim
    vim
    tmux
    zellij

    p7zip
    zip
    zstd
    lz4
    squashfsTools
    squashfuse
    imagemagick
    exiftool
    qrencode

    btop
    bandwhich
    lsof
    iperf3
    bind.dnsutils
    mtr
    netcat-gnu
    kmod
    usbutils
    rsync
    wget
    curl
    copyparty
    bash-completion

    gnupg
    pinentry-all
    pcsclite
    pcsc-tools
    ccid
    yubikey-manager

    direnv
    nix-direnv
    nixfmt

    xfsprogs
  ];

  programs.nh = {
    enable = true;
    flake = "/home/devin/dotfiles/nix";
  };
  environment.etc."u2f_keys".text = ''
    devin:ZaFwJEJH7ar3PAgcNKZhbx7A3s4cJL5wYmaTstkm8+aWFMXN0DtVaUTub+fvCPfjXgvX5RJJRwn9pk6sAfKtYg==,buMBzoX21pM46fqI9hliu0yNxcziebqjSb7yeDVbRq1FXHL5RCiBIZvfLnHanPk6Jaozj6YVO82sKjgbIfAa3w==,es256,+presence
  '';

  security.pam.u2f = {
    enable = true;
    settings = {
      authfile = "/etc/u2f_keys";
      origin = "pam://yubikey";
      cue = true;
      debug = false;
      control = "sufficient";
    };
  };

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    max-jobs = "auto";
    cores = 0;
    http-connections = 50;
    auto-optimise-store = true;
    trusted-users = [
      "root"
      "devin"
    ];
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
}
