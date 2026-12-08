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
  networking.networkmanager.enable = true;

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
    usbutils
    rsync
    wget
    curl
    bash-completion

    gnupg
    pinentry-all
    pcsclite
    pcsc-tools
    ccid
    yubikey-manager

    fira
    fira-code
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji

    direnv
    nix-direnv
    nixfmt

    xfsprogs
  ];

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
