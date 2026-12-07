{
  config,
  pkgs,
  lib,
  username,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
  ];

  roles = {
    dev.enable = true;
    desktop.enable = false;
    gaming.enable = false;
  };

  networking.hostName = "nemos";

  services.qemuGuest.enable = true;
  services.spice-vdagentd.enable = true;

  boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  hardware.enableRedistributableFirmware = true;

  system.stateVersion = "26.11";
}
